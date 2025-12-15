import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:commandline_splitter2/commandline_splitter2.dart' as cmdsplit;
import 'package:uuid/uuid.dart';

var uuid = const Uuid();

enum RunStatus {
  pending,
  running,
  success,
  failed,
  timeout,
  internalError,
  connectionError,
  remoteError,
  error,
  unknown;

  bool get isFinished =>
      this == .success ||
      this == .failed ||
      this == .timeout ||
      this == .internalError ||
      this == .connectionError ||
      this == .remoteError ||
      this == .error ||
      this == .unknown;
}

class RunResult {
  final RunStatus stat;
  final int exitCode;
  final String stdout;
  final String stderr;

  RunResult(this.stat, this.exitCode, this.stdout, this.stderr);

  @override
  String toString() {
    return 'RunResult(stat: $stat, exitCode: $exitCode, stdout: $stdout, stderr: $stderr)';
  }
}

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
    );
  } on TimeoutException {
    // 重新抛出超时异常，让调用者捕获
    return RunResult(.timeout, 137, '', 'timeout');
  }
}

enum SourceType { filePath, codeString }

///代码执行器基类
abstract class Runner {
  Map<String, RunResult> pool = {};

  Future<RunResult> run({
    required SourceType sourceType,
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimit,
    Map<String, String> args = const {},
  });

  String start({
    required SourceType sourceType,
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimit,
    Map<String, String> args = const {},
  }) {
    var id = uuid.v4();
    pool[id] = RunResult(RunStatus.running, -1, '', '');

    unawaited(
      run(
        sourceType: sourceType,
        source: source,
        input: input,
        timeLimit: timeLimit,
        memoryLimit: memoryLimit,
        args: args,
      ).then((result) => pool[id] = result),
    );

    return id;
  }

  RunResult fetch(String id) {
    return pool[id] ??
        RunResult(RunStatus.internalError, -1, '', 'No such run ID');
  }

  Stream<RunResult> startAndWatch({
    required SourceType sourceType,
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimit,
    Map<String, String> args = const {},
    Duration pollInterval = const Duration(milliseconds: 100),
  }) async* {
    var id = start(
      sourceType: sourceType,
      source: source,
      input: input,
      timeLimit: timeLimit,
      memoryLimit: memoryLimit,
      args: args,
    );

    RunResult? result;
    do {
      result = fetch(id);
      yield result;
      await Future.delayed(pollInterval);
    } while (!result.stat.isFinished);
  }
}

///本地执行器，接收可执行文件路径和参数列表（文件路径/源代码字符串），参数列表中可包含宏变量
class LocalRunner extends Runner {
  final String executable;
  final List<String> argsWhenFilePath;
  final List<String> argsWhenCodeString;

  LocalRunner({
    required this.executable,
    required this.argsWhenFilePath,
    required this.argsWhenCodeString,
  });

  LocalRunner.fromArgsString({
    required this.executable,
    required String argsStringWhenFilePath,
    required String argsStringWhenCodeString,
  }) : argsWhenFilePath = cmdsplit.split(argsStringWhenFilePath),
       argsWhenCodeString = cmdsplit.split(argsStringWhenCodeString);

  LocalRunner.python({
    this.executable = 'python',
    this.argsWhenFilePath = const [r'$Source$'],
    this.argsWhenCodeString = const ['-c', r'$Source$'],
  });

  List<String> macroReplacement(
    List<String> args,
    SourceType sourceType,
    String source,
  ) {
    var randomIds = List.generate(10, (_) => uuid.v4());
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
    required SourceType sourceType,
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimit,
    Map<String, String> args = const {},
  }) async {
    return await executeCommandWithInput(
      executable,
      sourceType == SourceType.filePath
          ? macroReplacement(argsWhenFilePath, sourceType, source)
          : macroReplacement(argsWhenCodeString, sourceType, source),
      input,
      timeout: timeLimit,
    );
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
//     int? memoryLimit,
//     Map<String, String> args = const {},
//   }) async {}
// }

///test code
void main() async {
  LocalRunner myRunner = .fromArgsString(
    executable: 'python',
    argsStringWhenFilePath: r'$Source$',
    argsStringWhenCodeString: r'-c $Source$',
  );
  // var id = myRunner.start(
  //   sourceType: .filePath,
  //   source: './dev/example_python_script.py',
  //   input: 'hello',
  // );

  await for (var result in myRunner.startAndWatch(
    sourceType: .filePath,
    source: '''./test/example_python_script.py''',
    input: 'Hello, World!',
  )) {
    print(result);
    await Future.delayed(Duration(milliseconds: 1000));
  }
}
