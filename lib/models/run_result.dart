import 'dart:typed_data';
import 'package:equatable/equatable.dart';

import 'run_status.dart';

class RunResult extends Equatable {
  final RunStatus stat;
  final int exitCode;
  final Uint8List stdout;
  final Uint8List stderr;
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
    return 'RunResult(stat: $stat, exitCode: $exitCode, stdout: ${stdout.length} bytes, stderr: ${stderr.length} bytes, timeUsed: $timeUsed, memoryUsedBytes: $memoryUsedBytes)';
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
