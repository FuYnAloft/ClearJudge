// code_runner.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:clear_judge/models/run_result.dart';
import 'package:commandline_splitter2/commandline_splitter2.dart' as cmdsplit;
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// 纯粹的执行器接口
/// 职责：只负责单次运行代码，不关心并发、ID或状态存储
abstract class CodeRunner {
  /// 运行代码
  /// [onProcess]: 可选回调，用于将底层 Process 暴露给调用者（以便取消）
  Future<RunResult> run({
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
    void Function(Process process)? onProcess,
  });
}

/// 运行外部命令，并设置超时及流处理的辅助函数
Future<RunResult> executeCommandWithInput(
  String executable,
  List<String> arguments,
  String input, {
  Duration? timeout,
  void Function(Process process)? onProcess,
}) async {
  final Process process = await Process.start(
    executable,
    arguments,
    runInShell: true,
  );

  // 立即回调，把 process 交出去
  if (onProcess != null) {
    onProcess(process);
  }

  // 1. 塞入数据并关闭 stdin
  // 注意：如果 input 非常大，建议使用 addStream 并在之前捕获错误，这里简化处理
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
  } on TimeoutException catch (_) {
    // 返回超时状态
    return RunResult(
      .timeout,
      137,
      '',
      'Execution timed out',
      timeUsed: timeout,
    );
  } catch (e) {
    // 其他未捕获异常
    return RunResult(.internalError, -1, '', e.toString());
  }
}

/// 本地执行器
/// 负责进行宏替换并调用本地系统命令
class LocalRunner extends CodeRunner {
  final String executable;
  final String argumentsString;

  LocalRunner({required this.executable, required this.argumentsString});

  /// 宏替换逻辑
  String macroReplacement(String args, String source) {
    final Map<String, String> randomCache = {};

    // 匹配 $Source$ 或 $Random$ 或 $Random1~9$
    final RegExp macroRegExp = RegExp(r'\$(Source|Random[1-9]?)\$');

    return args.replaceAllMapped(macroRegExp, (Match match) {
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
    required String source,
    required String input,
    Duration? timeLimit,
    int? memoryLimitBytes,
    Map<String, String> args = const {},
    void Function(Process process)? onProcess,
  }) async {
    // 1. 进行宏替换
    final replaced = macroReplacement(argumentsString, source);

    // 2. 拆分参数字符串为列表
    final argList = cmdsplit.split(replaced);

    // 3. 执行
    return await executeCommandWithInput(
      executable,
      argList,
      input,
      timeout: timeLimit,
      onProcess: onProcess,
    );
  }
}
