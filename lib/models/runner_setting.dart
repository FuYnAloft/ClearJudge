import './runner_location.dart';

class RunnerSetting {
  final RunnerLocation location;

  /// executable path in local mode. url base in remote mode.
  final String base;

  /// arguments list. useless in remote mode.
  final List<String>? Arguments;
}
