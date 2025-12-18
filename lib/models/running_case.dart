import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/services/job_manager.dart';

import 'test_case.dart';

class RunningCase {
  final JobManager manager;
  final String id;
  final TestCase testCase;

  RunningCase({
    required this.manager,
    required this.id,
    required this.testCase,
  });

  RunResult fetch() => manager.fetch(id);

  Stream<RunResult> watch() => manager.watch(id);
}
