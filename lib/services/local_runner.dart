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

Future<RunResult> executeCommandWithInput(
  String executable,
  List<String> arguments,
  Uint8List input, {
  bool runInShell = false,
  Duration? timeout, // 传 null 则默认 5 分钟
  String? workingDirectory,
  void Function(Process? process)? onRegister,
}) async {
  final Stopwatch stopwatch = Stopwatch();
  Process? process;
  Timer? timeoutTimer;

  // 这里的 Completer 用于处理“超时”与“正常退出”的竞态
  final Completer<int?> exitCodeCompleter = Completer<int?>();

  try {
    // 1. 启动进程
    process = await Process.start(
      executable,
      arguments,
      runInShell: runInShell,
      workingDirectory:
          (workingDirectory != null && workingDirectory.isNotEmpty)
          ? workingDirectory
          : null,
    );

    // 注册回调
    onRegister?.call(process);

    // 2. 预先绑定 stdout/stderr (使用 BytesBuilder 优化内存与性能)
    // 注意：这里只建立流的监听，不 await，最后再取结果
    final stdoutFuture = process.stdout
        .fold<BytesBuilder>(BytesBuilder(), (b, d) => b..add(d))
        .then((b) => b.takeBytes());

    final stderrFuture = process.stderr
        .fold<BytesBuilder>(BytesBuilder(), (b, d) => b..add(d))
        .then((b) => b.takeBytes());

    // 3. 处理输入与开始计时
    // 逻辑：写入内存 -> 启动计时 -> 强制刷入系统管道 -> 异步关闭
    try {
      process.stdin.add(input);

      // === 计时开始 ===
      stopwatch.start();

      // 异步处理 Flush 和 Close，不 await
      process.stdin
          .flush()
          .then((_) => process?.stdin.close())
          .catchError((_) {});
    } catch (e) {
      // 如果进程启动瞬间就挂了，写入可能会失败，这里吞掉异常继续获取 exitCode
      Log.d('Write to stdin failed: $e');
    }

    // 4. 设置超时保护
    // 修复 Bug：现在如果 timeout 为 null，effectiveTimeout 会生效并启动 Timer
    final effectiveTimeout = timeout ?? const Duration(minutes: 5);

    timeoutTimer = Timer(effectiveTimeout, () {
      if (!exitCodeCompleter.isCompleted) {
        exitCodeCompleter.complete(null); // null 标记超时
        killProcessTree(process!); // 确保杀进程，假设你有这个工具函数
      }
    });

    // 5. 监听进程退出
    process.exitCode.then((code) {
      if (!exitCodeCompleter.isCompleted) {
        exitCodeCompleter.complete(code);
      }
    });

    // 6. 等待结果（正常退出 或 超时）
    final int? exitCode = await exitCodeCompleter.future;

    // === 计时停止 ===
    stopwatch.stop();

    // 7. 处理不同的退出情况
    if (exitCode == null) {
      // 超时情况
      return RunResult(
        .timeout,
        137, // 137 通常是 kill -9 的状态码
        Uint8List(0),
        Uint8List(0),
        timeUsed: effectiveTimeout,
      );
    }

    // 正常退出，安全地获取输出流
    final Uint8List stdout = await stdoutFuture;
    final Uint8List stderr = await stderrFuture;

    return RunResult(
      exitCode == 0 ? .success : .failed,
      exitCode,
      stdout,
      stderr,
      timeUsed: stopwatch.elapsed,
    );
  } catch (e, _) {
    // 8. 捕获所有未预料的异常（包括 Process.start 失败）
    // 比如：可执行文件不存在、没有执行权限等
    stopwatch.stop(); // 停止计时

    onRegister?.call(null); // 注册 null，标明不是被取消了

    return RunResult(
      .internalError,
      -1,
      Uint8List(0),
      utf8.encode('Internal Error: $e'),
      timeUsed: stopwatch.elapsed, // 即使出错也返回已消耗的时间
    );
  } finally {
    // 9. 清理资源
    timeoutTimer?.cancel();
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
    // Linux/macOS：Process.start 不会给子进程新建进程组，子进程和本应用同组，
    // 所以不能用 `kill -9 -$pid` 按进程组杀（实测它返回 0 但谁也没杀掉）。
    // 这里先暂停主进程防止它继续派生，再找出所有后代进程逐个 SIGKILL。
    process.kill(ProcessSignal.sigstop);
    final descendants = await _collectDescendantPids(pid);
    for (final childPid in descendants.reversed) {
      Process.killPid(childPid, ProcessSignal.sigkill);
    }
    process.kill(ProcessSignal.sigkill);
    Log.d('Killed process $pid and ${descendants.length} descendant(s)');
  }
}

/// 用 `pgrep -P` 逐层找出 [rootPid] 的所有后代进程（不含自身），仅用于 Linux/macOS
Future<List<int>> _collectDescendantPids(int rootPid) async {
  final result = <int>[];
  var frontier = [rootPid];
  try {
    while (frontier.isNotEmpty) {
      final next = <int>[];
      for (final parent in frontier) {
        // 没有子进程时 pgrep 退出码为 1、输出为空
        final res = await Process.run('pgrep', ['-P', '$parent']);
        for (final line in (res.stdout as String).split('\n')) {
          final child = int.tryParse(line.trim());
          if (child != null) next.add(child);
        }
      }
      result.addAll(next);
      frontier = next;
    }
  } catch (e) {
    // 没有 pgrep 时退化为只杀主进程
    Log.w('Failed to list descendants of PID $rootPid: $e');
  }
  return result;
}

/// 本地执行器
/// 负责进行宏替换并调用本地系统命令
class LocalRunner extends CodeRunner {
  static const Uuid _uuid = Uuid();

  // 跟踪所有正在运行的进程
  final Map<String, Process?> _runningProcesses = {};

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
        onRegister: (Process? process) {
          _runningProcesses[runId] = process;
          if (process != null) {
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
    final processesToKill = Map<String, Process?>.from(_runningProcesses);

    // 清空映射表
    _runningProcesses.clear();

    // 杀死所有正在运行的进程
    for (final MapEntry(:key, value: process) in processesToKill.entries) {
      if (process == null) continue; // 跳过 null 进程
      killProcessTree(
        process,
      ).onError((e, _) => Log.e('Error killing process $key: $e'));
    }

    Log.i(
      'Cancelled all running processes. Total cancelled: ${processesToKill.length}',
    );
  }
}
