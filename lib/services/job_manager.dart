import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:clear_judge/models/run_result.dart';
import 'package:uuid/uuid.dart';

import 'code_runner.dart';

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
  CodeRunner runner; // 底层执行器（改为可替换）
  final int concurrencyLimit;

  // 状态存储池：ID -> Result
  final Map<String, RunResult> _pool = {};

  // 活跃进程池：ID -> Process (用于取消运行中的任务)
  final Map<String, Process> _activeProcesses = {};

  // 排队系统
  final Queue<_QueuedJob> _queue = Queue<_QueuedJob>();
  int _currentRunning = 0;

  // 状态流控制器缓存 (用于 watch)
  final Map<String, StreamController<RunResult>> _controllers = {};

  JobManager({CodeRunner? runner, this.concurrencyLimit = 2})
    : runner = runner ?? VoidRunner(),
      assert(concurrencyLimit > 0, 'Concurrency limit must be positive');

  /// 在运行时替换 runner，注意：仅对尚未安排的任务生效
  void setRunner(CodeRunner newRunner) {
    runner = newRunner;
  }

  /// 提交任务，返回任务 ID
  String submit({
    required String source,
    required String inputPath,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
  }) {
    final id = _uuid.v7();

    // 1. 初始化状态：Pending
    _updateStatus(id, RunResult(.pending, -1, '', ''));

    // 捕获提交时的 runner，使已安排的任务保持使用提交时的 runner
    final CodeRunner capturedRunner = runner;

    // 2. 封装任务逻辑（闭包中使用 capturedRunner）
    final job = _QueuedJob(
      id: id,
      task: () async {
        await _executeJob(
          id,
          source,
          inputPath,
          timeLimit,
          memoryLimitBytes,
          args,
          runnerUsed: capturedRunner,
        );
      },
    );

    // 3. 调度
    if (_currentRunning < concurrencyLimit) {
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
    if (_queue.isNotEmpty && _currentRunning < concurrencyLimit) {
      final nextJob = _queue.removeFirst();
      _runJob(nextJob);
    }
  }

  /// 内部：执行核心逻辑
  Future<void> _executeJob(
    String id,
    String source,
    String inputPath,
    Duration? timeLimit,
    int? mem,
    Map<String, String> args, {
    CodeRunner? runnerUsed, // 可选：由提交时捕获的 runner 覆盖
  }) async {
    final usedRunner = runnerUsed ?? runner;

    // 1. 更新状态：Running
    // 只有真正开始执行时才变为 Running
    _updateStatus(id, RunResult(.running, -1, '', ''));

    StreamSubscription<RunResult>? sub;
    try {
      // 2. 调用底层 Runner（使用 usedRunner），得到状态流
      final stream = usedRunner.run(
        source: source,
        inputPath: inputPath,
        timeLimit: timeLimit,
        memoryLimitBytes: mem,
        args: args,
        onProcess: (proc) {
          // 如果任务在启动瞬间(进入run方法但还没返回Process时)已经被取消
          // 此时 pool 里的状态应该已经被 set 成了 canceled (这里用 internalError 模拟)
          // 那么我们需要直接杀死这个刚诞生的进程
          if (_pool[id]?.stat == .canceled &&
              _pool[id]?.stderr == 'Canceled (Queue)') {
            proc.kill(ProcessSignal.sigkill);
          } else {
            _activeProcesses[id] = proc;
          }
        },
      );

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
            _updateStatus(id, RunResult(.internalError, -1, '', e.toString()));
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
        _updateStatus(id, RunResult(.internalError, -1, '', e.toString()));
      }
    } finally {
      // 清理订阅与进程引用
      await sub?.cancel();
      _activeProcesses.remove(id);
    }
  }

  /// 取消任务
  void cancel(String id) {
    // 情况 A: 任务还在排队
    int lenBefore = _queue.length;
    // 从队列中移除任务
    _queue.removeWhere((job) => job.id == id);

    if (_queue.length < lenBefore) {
      // 说明成功从队列移除
      _updateStatus(id, RunResult(.canceled, -1, '', 'Canceled (Queue)'));
      return;
    }

    // 情况 B: 任务正在运行
    if (_activeProcesses.containsKey(id)) {
      _activeProcesses[id]?.kill(ProcessSignal.sigkill);
      _activeProcesses.remove(id);
      _updateStatus(id, RunResult(.canceled, -1, '', 'Canceled (Running)'));
    }

    // 情况 C: 任务已经结束或 ID 不存在 -> 无需操作
  }

  /// 获取当前状态快照
  RunResult fetch(String id) {
    return _pool[id] ?? RunResult(.internalError, -1, '', 'ID not found');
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
}
