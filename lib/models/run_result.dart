import 'package:equatable/equatable.dart';

import 'run_status.dart';

class RunResult extends Equatable {
  final RunStatus stat;
  final int exitCode;
  final String stdout;
  final String stderr;
  final Duration? timeUsed;
  final int? memoryUsedBytes;

  const RunResult(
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

  @override
  List<Object?> get props => [
    stat,
    exitCode,
    stdout,
    stderr,
    timeUsed,
    memoryUsedBytes,
  ];
}
