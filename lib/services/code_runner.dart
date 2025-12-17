import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:clear_judge/models/run_result.dart';
import 'package:commandline_splitter2/commandline_splitter2.dart' as cmdsplit;
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// 运行外部命令，并设置超时。
Future<RunResult> executeCommandWithInput(
  String executable,
  List<String> arguments,
  String input, {
  Duration? timeout,
}) async {
  final Process process = await Process.start(
    executable,
    arguments,
    runInShell: true,
  );

  // 1. 塞入数据并关闭 stdin
  process.stdin.write(input);
  await process.stdin.close();

  // 2. 异步捕获 stdout 和 stderr
  final Future<String> stdoutFuture = process.stdout
      .transform(utf8.decoder)
      .join();
  final Future<String> stderrFuture = process.stderr
      .transform(utf8.decoder)
      .join();

  // 3. 整合所有等待任务
  final allFutures = Future.wait([
    stdoutFuture,
    stderrFuture,
    process.exitCode,
  ]);

  try {
    // 记录开始时间
    final startTime = DateTime.now();
    // 使用 timeout() 设置超时限制
    final List<dynamic> results = await allFutures.timeout(
      timeout ?? const Duration(minutes: 5),
      onTimeout: () {
        // 超时时，尝试杀死进程（使用 SIGKILL），并抛出异常
        process.kill(ProcessSignal.sigkill);
        throw TimeoutException(
          'Command execution timed out after ${(timeout ?? const Duration(minutes: 5)).inSeconds} seconds.',
        );
      },
    );

    final String stdout = results[0] as String;
    final String stderr = results[1] as String;
    final int exitCode = results[2] as int;

    return RunResult(
      exitCode == 0 ? .success : .failed,
      exitCode,
      stdout,
      stderr,
      timeUsed: DateTime.now().difference(startTime),
    );
  } on TimeoutException {
    // 重新抛出超时异常，让调用者捕获
    return RunResult(.timeout, 137, '', 'timeout', timeUsed: timeout);
  }
}

///代码执行器基类
abstract class CodeRunner {
  Future<RunResult> run({
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
  });

  String start({
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
  });

  RunResult fetch(String id);

  Stream<RunResult> watch(
    String id, {
    Duration pollInterval = const Duration(milliseconds: 100),
  });

  Stream<RunResult> startAndWatch({
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
    Duration pollInterval = const Duration(milliseconds: 100),
  });
}

///本地执行器，接收可执行文件路径和参数字符串（整个参数以字符串形式保存）
// 参数字符串中暂不进行任何宏替换，最终执行时按空白拆分为参数列表
class LocalRunner extends CodeRunner {
  final String executable;
  final String argumentsString;

  LocalRunner({required this.executable, required this.argumentsString});

  // 任务池与控制逻辑移到这里
  Map<String, RunResult> pool = {};

  // 暂不实现宏替换，直接返回原始参数字符串
  String macroReplacement(String args, String source) {
    final Map<String, String> randomCache = {};

    final RegExp macroRegExp = RegExp(r'\$(Source|Random[1-9]?)\$');

    return args.replaceAllMapped(macroRegExp, (Match match) {
      // 获取匹配到的完整宏字符串，例如 "$Source$" 或 "$Random1$"
      final String macro = match.group(0)!;

      // 1. 处理 $Source$
      if (macro == r'$Source$') {
        return source;
      }

      // 2. 处理 $Random$ 系列
      if (!randomCache.containsKey(macro)) {
        randomCache[macro] = _uuid.v4();
      }

      return randomCache[macro]!;
    });
  }

  @override
  Future<RunResult> run({
    required String source, // 只接受文件路径字符串
    required String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
  }) async {
    // 在最终执行时将参数字符串按空白拆分为列表
    final replaced = macroReplacement(argumentsString, source);
    final argList = cmdsplit.split(replaced);

    return await executeCommandWithInput(
      executable,
      argList,
      input,
      timeout: timeLimit,
    );
  }

  @override
  String start({
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
  }) {
    var id = _uuid.v7();
    pool[id] = RunResult(.running, -1, '', '');

    unawaited(
      run(
            source: source,
            input: input,
            timeLimit: timeLimit,
            memoryLimitBytes: memoryLimitBytes,
            args: args,
          )
          .then((result) => pool[id] = result)
          .catchError(
            (error) =>
                pool[id] = RunResult(.internalError, -1, '', error.toString()),
          ),
    );

    return id;
  }

  @override
  RunResult fetch(String id) {
    return pool[id] ?? RunResult(.internalError, -1, '', 'No such run ID');
  }

  @override
  Stream<RunResult> watch(
    String id, {
    Duration pollInterval = const Duration(milliseconds: 100),
  }) async* {
    RunResult? result;
    do {
      result = fetch(id);
      yield result;
      await Future.delayed(pollInterval);
    } while (!result.stat.isFinished);
  }

  @override
  Stream<RunResult> startAndWatch({
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
    Duration pollInterval = const Duration(milliseconds: 100),
  }) async* {
    var id = start(
      source: source,
      input: input,
      timeLimit: timeLimit,
      memoryLimitBytes: memoryLimitBytes,
      args: args,
    );
    await for (var result in watch(id, pollInterval: pollInterval)) {
      yield result;
    }
  }
}

class LocalRunnerWithConcurrencyLimit extends LocalRunner {
  final int concurrencyLimit;
  int _currentRunning = 0;
  final Queue<Function> _taskQueue = Queue<Function>();

  LocalRunnerWithConcurrencyLimit({
    required super.executable,
    required super.argumentsString,
    this.concurrencyLimit = 2,
  }) : assert(concurrencyLimit > 0, 'Concurrency limit must be positive');

  Future<RunResult> _executeWithLimit(
    String source,
    String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args, {
    void Function()? onStart,
  }) async {
    // 如果当前运行数达到上限，则加入队列
    if (_currentRunning >= concurrencyLimit) {
      final completer = Completer<RunResult>();
      _taskQueue.add(() async {
        try {
          // 重新调用自身尝试执行，透传 onStart
          final result = await _executeWithLimit(
            source,
            input,
            timeLimit,
            memoryLimitBytes,
            args,
            onStart: onStart,
          );
          completer.complete(result);
        } catch (e, stackTrace) {
          completer.completeError(e, stackTrace);
        }
      });
      return completer.future;
    } else {
      // 有空闲槽位，开始执行
      _currentRunning++;

      // 关键点：真正开始执行前，回调通知状态变更（Pending -> Running）
      if (onStart != null) {
        onStart();
      }

      try {
        return await super.run(
          source: source,
          input: input,
          timeLimit: timeLimit,
          memoryLimitBytes: memoryLimitBytes,
          args: args,
        );
      } finally {
        // 执行完毕（无论成功失败），释放槽位并触发下一个任务
        _currentRunning--;
        if (_taskQueue.isNotEmpty) {
          final nextTask = _taskQueue.removeFirst();
          nextTask();
        }
      }
    }
  }

  @override
  Future<RunResult> run({
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
  }) {
    return _executeWithLimit(source, input, timeLimit, memoryLimitBytes, args);
  }

  @override
  String start({
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
  }) {
    var id = _uuid.v7();
    // 1. 初始状态设为 Pending (排队中)
    pool[id] = RunResult(.pending, -1, '', '');

    unawaited(
      _executeWithLimit(
            source,
            input,
            timeLimit,
            memoryLimitBytes,
            args,
            onStart: () {
              // 2. 获得执行槽位后，状态更新为 Running
              pool[id] = RunResult(.running, -1, '', '');
            },
          )
          .then((result) => pool[id] = result)
          .catchError(
            (error) =>
                pool[id] = RunResult(.internalError, -1, '', error.toString()),
          ),
    );

    return id;
  }
}

// TODO: 远程执行器，接收远程服务器地址和认证信息，上传代码并执行，获取结果
// class RemoteRunner extends Runner {
//   @override
//   Future<RunResult> run({
//     required SourceType sourceType,
//     required String source,
//     required String input,
//     Duration? timeLimit,
//     int? memoryLimitBytes,
//     Map<String, String> args = const {},
//   }) async {}
// }
