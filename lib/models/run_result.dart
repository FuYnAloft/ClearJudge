import 'run_status.dart';

class RunResult {
  final RunStatus stat;
  final int exitCode;
  final String stdout;
  final String stderr;
  final Duration? timeUsed;
  final int? memoryUsedBytes;

  RunResult(
    this.stat,
    this.exitCode,
    this.stdout,
    this.stderr, {
    this.timeUsed,
    this.memoryUsedBytes,
  });

  @override
  String toString() {
    return 'RunResult(stat: $stat, exitCode: $exitCode, stdout: $stdout, stderr: $stderr, timeUsed: $timeUsed, memoryUsedBytes: $memoryUsedBytes)';
  }
}
