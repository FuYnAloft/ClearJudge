import 'package:clear_judge/models/run_result.dart';

import 'package:clear_judge/models/runner_defs.dart';

import 'code_runner.dart';

class RemoteRunner extends CodeRunner {
  @override
  Future<void> cancelAll() {
    // TODO: implement cancelAll
    throw UnimplementedError();
  }

  @override
  Future<bool> checkBaseAvailable(String base) {
    // TODO: implement checkBaseAvailable
    throw UnimplementedError();
  }

  @override
  Future<List<RunnerField>> getConfigurableFields({String? base}) {
    // TODO: implement getConfigurableFields
    throw UnimplementedError();
  }

  @override
  Stream<RunResult> run(RunRequest request) {
    // TODO: implement run
    throw UnimplementedError();
  }
}
