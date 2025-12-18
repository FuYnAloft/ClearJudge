import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/models/running_case.dart';

class RunningCaseProvider extends ChangeNotifier {
  final RunningCase runningCase;
  RunResult? _result;
  StreamSubscription<RunResult>? _subscription;

  RunningCaseProvider(this.runningCase);

  RunResult? get result => _result;

  void startWatch() {
    if (_subscription != null) return;

    try {
      final fetched = runningCase.fetch();
      if (_result != fetched) {
        _result = fetched;
        notifyListeners();
      }
    } catch (e) {
      // 忽略初始获取错误
    }

    _subscription = runningCase.watch().listen(
      (newResult) {
        if (_result != newResult) {
          _result = newResult;
          notifyListeners();
        }
      },
      onError: (error) {
        if (kDebugMode) {
          print('Error watching running case: $error');
        }
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
