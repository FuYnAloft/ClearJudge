import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/models/run_status.dart';
import 'package:commandline_splitter2/commandline_splitter2.dart' as cmdsplit;
import 'package:uuid/uuid.dart';

var uuid = const Uuid();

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
        // 超时时，尝试杀死进程，并抛出异常
        process.kill();
        throw TimeoutException(
          'Command execution timed out after ${timeout?.inSeconds} seconds.',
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

///本地执行器，接收可执行文件路径和参数列表（文件路径），参数列表中可包含宏变量
class LocalRunner extends CodeRunner {
  final String executable;
  final List<String> arguments;

  LocalRunner({required this.executable, required this.arguments});

  LocalRunner.fromArgsString({
    required this.executable,
    required String argumentsString,
  }) : arguments = cmdsplit.split(argumentsString);

  // 任务池与控制逻辑移到这里
  Map<String, RunResult> pool = {};

  List<String> macroReplacement(List<String> args, String source) {
    var randomIds = List.generate(10, (_) => uuid.v7());
    return args.map((arg) {
      switch (arg) {
        case r'$Source$':
          return source;
        default:
          if (arg.startsWith(r'$RandomId')) {
            var index = int.tryParse(arg.substring(10));
            if (index != null && index >= 0 && index < randomIds.length) {
              return randomIds[index];
            }
          }
          return arg;
      }
    }).toList();
  }

  @override
  Future<RunResult> run({
    required String source, // 只接受文件路径字符串
    required String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
  }) async {
    // 现在直接把 source 当作文件路径使用（不再区分 SourceType）
    return await executeCommandWithInput(
      executable,
      macroReplacement(arguments, source),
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
    var id = uuid.v7();
    pool[id] = RunResult(RunStatus.running, -1, '', '');

    unawaited(
      run(
        source: source,
        input: input,
        timeLimit: timeLimit,
        memoryLimitBytes: memoryLimitBytes,
        args: args,
      ).then((result) => pool[id] = result),
    );

    return id;
  }

  @override
  RunResult fetch(String id) {
    return pool[id] ??
        RunResult(RunStatus.internalError, -1, '', 'No such run ID');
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
