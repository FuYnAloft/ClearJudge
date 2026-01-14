import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/utils/cache_manager.dart';
import 'package:clear_judge/utils/log.dart';
import 'package:commandline_splitter2/commandline_splitter2.dart' as cmdsplit;
import 'package:uuid/uuid.dart';
import 'package:clear_judge/models/runner_defs.dart';
import 'package:path/path.dart' as p;
import 'code_runner.dart';

/// 运行外部命令，并设置超时及流处理的辅助函数
Future<RunResult> executeCommandWithInput(
  String executable,
  List<String> arguments,
  Uint8List input, {
  Duration? timeout,
  String? workingDirectory,
}) async {
  final Process process = await Process.start(
    executable,
    arguments,
    runInShell: true,
    workingDirectory: (workingDirectory != null && workingDirectory.isNotEmpty)
        ? workingDirectory
        : null,
  );

  // 1. 塞入数据并关闭 stdin
  // 注意：如果 input 非常大，建议使用 addStream 并在之前捕获错误，这里简化处理
  process.stdin.add(input);
  await process.stdin.close();

  // 2. 异步捕获 stdout 和 stderr
  final Future<Uint8List> stdoutFuture = process.stdout
      .fold<List<int>>(
        <int>[],
        (previous, element) => previous..addAll(element),
      )
      .then((bytes) => Uint8List.fromList(bytes));
  final Future<Uint8List> stderrFuture = process.stderr
      .fold<List<int>>(
        <int>[],
        (previous, element) => previous..addAll(element),
      )
      .then((bytes) => Uint8List.fromList(bytes));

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
    // 注意：这里的 timeout 是针对整个执行过程的
    final List<dynamic> results = await allFutures.timeout(
      timeout ?? const Duration(minutes: 5),
      onTimeout: () {
        // 超时时，尝试杀死进程（使用 SIGKILL）
        process.kill(ProcessSignal.sigkill);
        throw TimeoutException(
          'Command execution timed out after ${(timeout ?? const Duration(minutes: 5)).inSeconds} seconds.',
        );
      },
    );

    final Uint8List stdout = results[0] as Uint8List;
    final Uint8List stderr = results[1] as Uint8List;
    final int exitCode = results[2] as int;

    return RunResult(
      exitCode == 0 ? .success : .failed,
      exitCode,
      stdout,
      stderr,
      timeUsed: DateTime.now().difference(startTime),
    );
  } on TimeoutException catch (_) {
    // 返回超时状态
    return RunResult(
      .timeout,
      137,
      Uint8List(0),
      utf8.encode('Execution timed out'),
      timeUsed: timeout,
    );
  } catch (e) {
    // 其他未捕获异常
    return RunResult(
      .internalError,
      -1,
      Uint8List(0),
      utf8.encode(e.toString()),
    );
  }
}

List<String> _splitCommandLine(String commandLine) {
  return cmdsplit
      .split(commandLine)
      .map(
        (part) =>
            (part.length >= 2 && part.startsWith('"') && part.endsWith('"'))
            ? part.substring(1, part.length - 1)
            : part,
      )
      .where((part) => part.isNotEmpty)
      .toList();
}

/// 本地执行器
/// 负责进行宏替换并调用本地系统命令
class LocalRunner extends CodeRunner {
  static const Uuid _uuid = Uuid();

  @override
  Future<bool> checkBaseAvailable(String base) async {
    return true; // TODO: 实际检查命令是否存在
  }

  @override
  Future<List<RunnerField>> getConfigurableFields({String? base}) async {
    // 本地运行器的字段是硬编码的
    return const [
      .new(
        key: 'args_string',
        label: 'Args',
        type: .text,
        scope: .settings,
        defaultValue: '',
      ),
      .new(
        key: 'time_limit',
        label: 'Time Limit (ms)',
        type: .number,
        scope: .run,
        defaultValue: 1000,
        numberRange: .new(1000, 30000, 1000),
      ),
      .new(
        key: 'extra_args',
        label: 'Extra Arguments',
        hint: '-O2 -Wall',
        type: .text,
        scope: .run,
      ),
      // TODO: workingDirectory 和 environmentVariables
    ];
  }

  /// 宏替换逻辑，也可以替换可执行
  String macroReplace(String args, String source, [String extra = '']) {
    String? random;

    // 匹配 $Source$ 或 $Random$ 或 $Extra$
    final RegExp macroRegExp = RegExp(r'\$(Source|Random|Extra)\$');

    return args.replaceAllMapped(macroRegExp, (Match match) {
      final String macro = match.group(0)!;
      switch (macro) {
        case r'$Source$':
          return source;
        case r'$Random$':
          random ??= _uuid.v4();
          return random!;
        case r'$Extra$':
          return extra;
        default:
          return macro; // 不变
      }
    });
  }

  @override
  Stream<RunResult> run(RunRequest request) async* {
    // 提取参数
    final String source = request.source;
    final String inputPath = request.inputPath;
    final executable = request.base;
    final String argumentsString = (request.config['args_string'] is String)
        ? request.config['args_string'] as String
        : '';
    final int timeLimitMs = (request.config['time_limit'] is int)
        ? request.config['time_limit'] as int
        : 1000;
    final String extraArgs = (request.config['extra_args'] is String)
        ? request.config['extra_args'] as String
        : '';
    final Duration timeLimit = Duration(milliseconds: timeLimitMs);

    // 返回开始运行
    yield RunResult(.running, -1, Uint8List(0), Uint8List(0));

    Uint8List inputBytes;
    try {
      inputBytes = await File(inputPath).readAsBytes();
    } catch (e) {
      yield RunResult(
        .internalError,
        -1,
        Uint8List(0),
        utf8.encode('Failed to read input file: $e'),
      );
      return;
    }

    try {
      // 进行宏替换并拆分参数

      final replacedExecutable = macroReplace(executable, source);
      final replacesedArgs = macroReplace(argumentsString, source, extraArgs);
      final argList = _splitCommandLine(replacesedArgs);
      final workingDirectory = p.join(
        CacheManager.cachePath,
        'local_runner_workdir',
        'case_${_uuid.v4()}',
      );

      Log.d('$replacedExecutable\n$replacesedArgs');
      Log.d(argList.toString());

      await Directory(workingDirectory).create(recursive: true);

      // 3. 调用已有的 executeCommandWithInput（保持不变），等待最终结果并 yield
      final finalResult = await executeCommandWithInput(
        // 如果 executable 是 $Source$，则替换为 source，用于执行exe或bash脚本等。
        replacedExecutable,
        argList,
        inputBytes,
        timeout: timeLimit,
        workingDirectory: workingDirectory,
      );

      yield finalResult;
    } catch (e) {
      // 发生异常时发出 internalError 并结束流
      yield RunResult(
        .internalError,
        -1,
        Uint8List(0),
        utf8.encode(e.toString()),
      );
      return;
    }
  }

  @override
  Future<void> cancelAll() {
    // TODO: implement cancelAll
    throw UnimplementedError();
  }
}
