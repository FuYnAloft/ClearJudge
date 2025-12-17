import './runner_location.dart';

class RunnerSetting {
  final RunnerLocation location;

  /// executable path in local mode. url base in remote mode.
  final String base;

  /// args string when source type is file path. use $Source$ as placeholder.
  /// useless in remote mode.
  final String argsStringWhenFilePath = ;

  /// args string when source type is code string. use $Source$ as placeholder.
  /// useless in remote mode.
  final String? argsStringWhenCodeString;
}
