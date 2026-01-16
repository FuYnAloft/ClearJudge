import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/models/runner_defs.dart';
import 'package:uuid/uuid.dart';

import 'code_runner.dart';
import 'local_runner.dart';
import 'remote_runner.dart';

const _uuid = Uuid();

/// 简单的队列项封装
class _QueuedJob {
  final String id;

  /// 这里存储的是一个闭包，执行它就会启动底层 Runner
  final Future<void> Function() task;

  _QueuedJob({required this.id, required this.task});
}

/// 任务调度器
/// 职责：并发控制、任务排队、ID管理、状态监控、取消任务
class JobManager {
  // 注册所有可用的 Runner 实现
  final Map<RunnerType, CodeRunner> _runnerRegistry = {
    .local: LocalRunner(),
    .remote: RemoteRunner(),
  };

  int _concurrencyLimit;

  // 状态存储池：ID -> Result
  final Map<String, RunResult> _pool = {};

  // 排队系统
  final Queue<_QueuedJob> _queue = Queue<_QueuedJob>();
  int _currentRunning = 0;

  // 状态流控制器缓存 (用于 watch)
  final Map<String, StreamController<RunResult>> _controllers = {};

  JobManager({int concurrencyLimit = 4})
    : _concurrencyLimit = concurrencyLimit,
      assert(concurrencyLimit > 0, 'Concurrency limit must be positive');

  CodeRunner getRunner(RunnerType type) {
    final runner = _runnerRegistry[type];
    if (runner == null) throw Exception("Unknown runner type: $type");
    return runner;
  }

  /// 获取当前并发限制
  int get concurrencyLimit => _concurrencyLimit;

  /// 检查是否无任务运行（包括正在运行和等待队列中的任务）
  bool get isIdle => _currentRunning == 0 && _queue.isEmpty;

  /// 设置新的并发限制
  void updateConcurrencyLimit(int newLimit) {
    assert(newLimit > 0, 'Concurrency limit must be positive');
    _concurrencyLimit = newLimit;

    // 如果新限制更大，尝试调度等待中的任务
    if (newLimit > _concurrencyLimit) {
      _scheduleNext();
    }
  }

  /// 提交任务，返回任务 ID
  String submit({
    required RunnerProfile profile, // 传入配置档案
    required Map<String, dynamic> dynamicValues, // 传入运行页填写的动态值
    required String source,
    required String inputPath,
    required String batchId,
  }) {
    // 1. 合并配置: Static (Settings) + Dynamic (Run Page)
    final mergedConfig = {...profile.staticConfig, ...dynamicValues};

    final request = RunRequest(
      source: source,
      inputPath: inputPath,
      base: profile.base,
      config: mergedConfig,
      batchId: batchId,
    );

    // 2. 获取对应的执行器
    final runner = _runnerRegistry[profile.type];
    if (runner == null) throw Exception("Unknown runner type: ${profile.type}");

    // 3. 创建任务 ID
    final id = _uuid.v4();

    // 初始化状态：Pending
    _updateStatus(id, RunResult(.pending, -1, Uint8List(0), Uint8List(0)));

    // 4. 封装任务逻辑
    final job = _QueuedJob(
      id: id,
      task: () async {
        await _executeJob(id, runner, request);
      },
    );

    // 5. 调度
    if (_currentRunning < _concurrencyLimit) {
      _runJob(job);
    } else {
      _queue.add(job);
    }

    return id;
  }

  /// 内部：实际将一个 Job 投入运行
  void _runJob(_QueuedJob job) {
    _currentRunning++;
    // 异步执行，不等待结果 (fire and forget)
    // 任务完成后的清理逻辑在 whenComplete 中处理
    job.task().whenComplete(() {
      _currentRunning--;
      _scheduleNext();
    });
  }

  /// 内部：调度队列中的下一个任务
  void _scheduleNext() {
    while (_queue.isNotEmpty && _currentRunning < _concurrencyLimit) {
      final nextJob = _queue.removeFirst();
      _runJob(nextJob);
    }
  }

  /// 内部：执行核心逻辑
  Future<void> _executeJob(
    String id,
    CodeRunner runner,
    RunRequest request,
  ) async {
    // 1. 更新状态：Running
    // 只有真正开始执行时才变为 Running
    _updateStatus(id, RunResult(.running, -1, Uint8List(0), Uint8List(0)));

    StreamSubscription<RunResult>? sub;
    try {
      // 2. 调用底层 Runner，得到状态流
      final stream = runner.run(request);

      // 3. 订阅流，实时推送状态
      final completer = Completer<void>();
      sub = stream.listen(
        (result) {
          // 如果任务已经有终态，则忽略后续（一般流会在终态后关闭）
          if (!(_pool[id]?.stat.isFinished ?? false)) {
            _updateStatus(id, result);
          }
        },
        onError: (e) {
          if (!(_pool[id]?.stat.isFinished ?? false)) {
            _updateStatus(
              id,
              RunResult(
                .internalError,
                -1,
                Uint8List(0),
                utf8.encode(e.toString()),
              ),
            );
          }
        },
        onDone: () {
          completer.complete();
        },
      );

      // 等待流结束
      await completer.future;
    } catch (e) {
      // 捕获订阅/流相关异常
      if (!(_pool[id]?.stat.isFinished ?? false)) {
        _updateStatus(
          id,
          RunResult(
            .internalError,
            -1,
            Uint8List(0),
            utf8.encode(e.toString()),
          ),
        );
      }
    } finally {
      // 清理订阅
      await sub?.cancel();
    }
  }

  /// 取消所有任务
  Future<void> cancelAll() async {
    // 1. 清空等待队列
    _queue.clear();

    // 2. 调用所有 Runner 的 cancelAll
    for (final runner in _runnerRegistry.values) {
      try {
        await runner.cancelAll();
      } catch (_) {
        // 忽略未实现的 Runner
      }
    }

    // 3. 将所有未完成的任务标记为 Canceled
    // 注意：这里只是更新状态，具体的进程终止由 runner.cancelAll() 负责
    final activeIds = _pool.keys
        .where((id) => !(_pool[id]?.stat.isFinished ?? true))
        .toList();

    for (final id in activeIds) {
      _updateStatus(
        id,
        RunResult(.canceled, -1, Uint8List(0), utf8.encode('Canceled All')),
      );
    }
  }

  /// 获取当前状态快照
  RunResult fetch(String id) {
    return _pool[id] ??
        RunResult(
          .internalError,
          -1,
          Uint8List(0),
          utf8.encode('ID not found'),
        );
  }

  /// 监控任务流
  /// 返回一个流，实时推送状态变更
  Stream<RunResult> watch(String id) {
    // 如果控制器已存在，直接返回其流
    if (_controllers.containsKey(id)) {
      return _controllers[id]!.stream;
    }

    // 创建新的控制器 (Broadcast 以支持多个监听者)
    final controller = StreamController<RunResult>.broadcast();
    _controllers[id] = controller;

    // 立即发送当前最新状态 (如果有)
    if (_pool.containsKey(id)) {
      controller.add(_pool[id]!);
    }

    // 如果任务已经处于终结状态，流可以关闭了 (但为了让监听者收到最后一条数据，通常异步关闭)
    if (_pool[id]?.stat.isFinished ?? false) {
      // 稍微延迟一下关闭，确保 listen 这里的微任务能收到数据
      Future.microtask(() => controller.close());
    }

    return controller.stream;
  }

  /// 统一更新状态并通知监听者
  void _updateStatus(String id, RunResult result) {
    _pool[id] = result;

    // 如果有监听者，推送更新
    if (_controllers.containsKey(id)) {
      final controller = _controllers[id]!;
      if (!controller.isClosed) {
        controller.add(result);

        // 如果是终结状态，关闭流并清理控制器
        if (result.stat.isFinished) {
          controller.close();
          _controllers.remove(id);
        }
      }
    }
  }

  // TODO: 检查是否可以安全清空
  void clearAllHistory() {
    _pool.clear();
  }
}
