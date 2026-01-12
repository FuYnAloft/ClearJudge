import './filled_runner_field.dart';

enum RunnerLocation { local, remote }

class RunnerConfig {
  final String name;

  /// [local] or [remote]
  final RunnerLocation location;

  /// executable path in local mode. url base in remote mode.
  final String base;

  /// arguments list. useless in remote mode.
  final List<String> arguments;

  /// time limit for code execution
  final Duration? timeLimit;

  /// memory limit for code execution in bytes
  final int? memoryLimitBytes;

  /// filled runner fields, used to configure the runner in the runner panel
  final List<FilledRunnerField> fields;

  RunnerConfig({
    this.name = 'default',
    required this.location,
    required this.base,
    this.arguments = const [],
    this.timeLimit,
    this.memoryLimitBytes,
    this.fields = const [],
  });
}
