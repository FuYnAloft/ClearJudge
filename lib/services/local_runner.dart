import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/models/runner_defs.dart';
import 'package:clear_judge/utils/cache_manager.dart';
import 'package:clear_judge/utils/log.dart';
import 'package:path/path.dart' as p;
import 'package:process_run/src/shell_utils.dart';
import 'package:uuid/uuid.dart';

import 'code_runner.dart';

/// 运行外部命令，并设置超时及流处理的辅助函数
Future<RunResult> executeCommandWithInput(
  String executable,
  List<String> arguments,
  Uint8List input, {
  bool runInShell = false,
  Duration? timeout,
  String? workingDirectory,
  void Function(Process? process)? onRegister, // 进程注册回调
}) async {
  final Process process = await Process.start(
    executable,
    arguments,
    runInShell: runInShell,
    workingDirectory: (workingDirectory != null && workingDirectory.isNotEmpty)
        ? workingDirectory
        : null,
  );

  // 调用注册回调，将进程传递给调用者
  onRegister?.call(process);

  // 立即记录开始时间（在进程启动后）
  final startTime = DateTime.now();

  // 设置超时保护
  final effectiveTimeout = timeout ?? const Duration(minutes: 5);
  Timer? timeoutTimer;
  bool timedOut = false;

  if (timeout != null) {
    timeoutTimer = Timer(effectiveTimeout, () {
      timedOut = true;
      unawaited(killProcessTree(process));
    });
  }

  // 异步写入 stdin（不阻塞主流程）
  unawaited(
    Future(() async {
      try {
        process.stdin.add(input);
        await process.stdin.close();
      } catch (e) {
        // 如果进程已经退出，写入可能会失败，这是正常的
        Log.d('Failed to write to stdin: $e');
      }
    }),
  );

  // 异步捕获 stdout 和 stderr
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

  // 整合所有等待任务
  final allFutures = Future.wait([
    stdoutFuture,
    stderrFuture,
    process.exitCode,
  ]);

  try {
    // 等待所有 Future 完成
    final List<dynamic> results = await allFutures;

    // 取消超时 Timer
    timeoutTimer?.cancel();

    // 检查是否超时
    if (timedOut) {
      return RunResult(
        .timeout,
        137,
        Uint8List(0),
        Uint8List(0),
        timeUsed: effectiveTimeout,
      );
    }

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
  } catch (e) {
    // 取消超时 Timer
    timeoutTimer?.cancel();

    // 检查是否是因为超时导致的异常
    if (timedOut) {
      return RunResult(
        .timeout,
        137,
        Uint8List(0),
        Uint8List(0),
        timeUsed: effectiveTimeout,
      );
    }

    // 其他未捕获异常
    return RunResult(
      .internalError,
      -1,
      Uint8List(0),
      utf8.encode(e.toString()),
    );
  }
}

Future<void> killProcessTree(Process process) async {
  final pid = process.pid;

  // 在 Windows 上使用 taskkill 命令终止整个进程树
  // /F: 强制终止  /T: 终止进程树  /PID: 指定进程ID
  if (Platform.isWindows) {
    try {
      final result = await Process.run('taskkill', [
        '/F',
        '/T',
        '/PID',
        pid.toString(),
      ], runInShell: false);
      if (result.exitCode == 0) {
        Log.d('Killed process tree with PID: $pid');
      } else {
        Log.w(
          'Failed to kill process tree with PID: $pid. '
          'Exit code: ${result.exitCode}, stderr: ${result.stderr}',
        );
      }
    } catch (e) {
      Log.e('Error using taskkill for process with PID: $pid: $e');
      // 如果 taskkill 失败，尝试使用普通的 kill
      process.kill(ProcessSignal.sigkill);
    }
  } else {
    // 在 Linux/macOS 上，发送 SIGKILL 到进程组
    // 使用负数 PID 来终止整个进程组
    try {
      final result = await Process.run(
        'kill',
        ['-9', '-$pid'], // 负号表示进程组
        runInShell: false,
      );
      if (result.exitCode == 0) {
        Log.d('Killed process group with PID: $pid');
      } else {
        Log.w('Failed to kill process group with PID: $pid');
        // 尝试普通的 kill
        process.kill(ProcessSignal.sigkill);
      }
    } catch (e) {
      Log.e('Error using kill for process with PID: $pid: $e');
      // 如果失败，尝试使用普通的 kill
      process.kill(ProcessSignal.sigkill);
    }
  }
}

/// 本地执行器
/// 负责进行宏替换并调用本地系统命令
class LocalRunner extends CodeRunner {
  static const Uuid _uuid = Uuid();

  // 跟踪所有正在运行的进程
  final Map<String, Process> _runningProcesses = {};

  @override
  Future<bool> checkBaseAvailable(String base) async {
    return true; // base现在只是一个标志，所以总是返回可以
  }

  @override
  Future<List<RunnerField>> getConfigurableFields({String? base}) async {
    // 本地运行器的字段是硬编码的
    return [
      .new(
        key: 'command_string',
        label: 'Command',
        type: .text,
        scope: .settings,
        defaultValue: '',
      ),
      .new(
        key: 'run_in_shell',
        label: 'Run in Shell',
        type: .bool,
        scope: .settings,
        defaultValue: false,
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
        hint: switch (base) {
          'python' || 'python3' => 'python不需要这个😋',
          'shell' => '需要执行的命令',
          _ => r'额外参数，可以在 $Extra$ 宏中使用',
        },
        type: .text,
        scope: .run,
      ),
      // TODO: workingDirectory 和 environmentVariables
    ];
  }

  /// 宏替换逻辑，也可以替换可执行
  static String macroReplace(
    String args,
    String source, [
    String extra = '',
    String batch = '',
  ]) {
    // 先单独处理 $Extra$
    final extraRegExp = RegExp(r'\$Extra\$');
    final replaced1 = args.replaceAllMapped(extraRegExp, (Match match) {
      final String macro = match.group(0)!;
      switch (macro) {
        case r'$Extra$':
          return extra;
        default:
          Log.e('Mistake in macro matching in step 1: matched $macro');
          return macro;
      }
    });

    String? random;

    // 匹配 $Source$ 或 $Random$ 或 $Batch$
    final macroRegExp = RegExp(r'\$(Source|Random|Batch)\$');
    final replaced2 = replaced1.replaceAllMapped(macroRegExp, (Match match) {
      final macro = match.group(0)!;
      switch (macro) {
        case r'$Source$':
          return source;
        case r'$Random$':
          random ??= _uuid.v4();
          return random!;
        case r'$Batch$':
          return batch;
        default:
          Log.e('Mistake in macro matching in step 2: matched $macro');
          return macro;
      }
    });

    return replaced2;
  }

  @override
  Stream<RunResult> run(RunRequest request) async* {
    // 提取参数
    final String source = request.source;
    final String inputPath = request.inputPath;
    final String batchId = request.batchId;
    final String commandString = (request.config['command_string'] is String)
        ? request.config['command_string'] as String
        : '';
    final bool runInShell = (request.config['run_in_shell'] is bool)
        ? request.config['run_in_shell'] as bool
        : false;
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

    // 生成唯一ID用于跟踪此次运行
    final runId = _uuid.v4();

    try {
      // 进行宏替换并拆分参数
      final replacesedCommand = macroReplace(
        commandString,
        source,
        extraArgs,
        batchId,
      );
      final commandList = shellSplit(replacesedCommand);
      final workingDirectory = p.join(
        CacheManager.cachePath,
        'local_runner_workdir',
        runId,
      );

      Log.d('$commandList');

      await Directory(workingDirectory).create(recursive: true);

      if (commandList.isEmpty) {
        yield RunResult(
          .internalError,
          -1,
          Uint8List(0),
          utf8.encode('No command provided to execute.'),
        );
        return;
      }

      // 3. 调用已有的 executeCommandWithInput，使用 onRegister 回调注册进程
      final finalResult = await executeCommandWithInput(
        commandList.first,
        commandList.sublist(1),
        inputBytes,
        runInShell: runInShell,
        timeout: timeLimit,
        workingDirectory: workingDirectory,
        onRegister: (process) {
          if (process != null) {
            _runningProcesses[runId] = process;
            Log.d('Registered process with ID: $runId, PID: ${process.pid}');
          }
        },
      );

      // 如果在执行过程中该进程已经被移除，说明可能被取消了
      if (!_runningProcesses.containsKey(runId)) {
        yield RunResult(
          .canceled,
          -1,
          Uint8List(0),
          utf8.encode('Execution was cancelled'),
        );
        return;
      }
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
    } finally {
      // 确保从映射表中移除
      _runningProcesses.remove(runId);
    }
  }

  @override
  Future<void> cancelAll() async {
    // 创建进程列表的副本，避免在迭代时修改
    final processesToKill = Map<String, Process>.from(_runningProcesses);

    // 清空映射表
    _runningProcesses.clear();

    // 杀死所有正在运行的进程
    for (final entry in processesToKill.entries) {
      try {
        await killProcessTree(entry.value);
      } catch (e) {
        Log.e('Error killing process ${entry.key}: $e');
      }
    }

    Log.i(
      'Cancelled all running processes. Total cancelled: ${processesToKill.length}',
    );
  }
}
