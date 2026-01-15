import 'dart:async';
import 'dart:collection';
import 'package:clear_judge/models/diff/diff_result.dart';
import 'package:clear_judge/utils/log.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import 'package:clear_judge/models/judge_status.dart';
import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/models/run_status.dart';
import 'package:clear_judge/models/test_case.dart';
import 'package:clear_judge/services/job_manager.dart';
import 'package:clear_judge/services/judger_service.dart';

import 'run_config_provider.dart';
import 'source_provider.dart';
import 'test_cases_provider.dart';

/// 单个测试点的视图状态模型
class CaseExecutionState {
  final TestCase testCase;

  JudgeStatus status;
  Duration? timeUsed;
  int? memoryUsedBytes;
  String? errorMessage; // 错误信息或 WA 详情
  DiffResult? diff;

  // 运行时的 Job ID，用于取消或追踪
  String? jobId;

  CaseExecutionState({required this.testCase, this.status = .pending});
}

// 统计信息模型
class Summary extends Equatable {
  final int total;
  final int ac;
  final int wa;
  final int re;
  final int tle; // 包括tle和mle

  const Summary({
    required this.total,
    required this.ac,
    required this.wa,
    required this.re,
    required this.tle,
  });

  @override
  List<Object?> get props => [total, ac, wa, re, tle];

  @override
  String toString() {
    return "Summary(total: $total, AC: $ac, WA: $wa, RE: $re, TLE/MLE: $tle)";
  }
}

class JudgeExecutionProvider extends ChangeNotifier {
  final JobManager _jobManager;
  final JudgerService _judgerService = JudgerService();

  // 状态列表：索引对应 UI 列表的顺序
  List<CaseExecutionState> _executionItems = [];

  // 所有的流订阅，用于在 Provider 销毁或重置时取消监听
  final List<StreamSubscription> _subscriptions = [];

  bool _isRunning = false;

  JudgeExecutionProvider(this._jobManager);

  // --- Getters ---

  bool get isRunning => _isRunning;

  /// 获取只读的结果列表
  List<CaseExecutionState> get items => UnmodifiableListView(_executionItems);

  /// 获取总体进度 (0.0 ~ 1.0)
  double get progress {
    if (_executionItems.isEmpty) return 0.0;
    final finishedCount = _executionItems
        .where((e) => e.status.isFinished)
        .length;
    return finishedCount / _executionItems.length;
  }

  Summary get summary {
    int ac = 0, wa = 0, tle = 0, re = 0;
    for (final item in _executionItems) {
      switch (item.status) {
        case .accepted:
          ac++;
        case .wrongAnswer:
          wa++;
        case .timeLimitExceeded || .memoryLimitExceeded:
          tle++;
        case .runtimeError:
          re++;
        default:
      }
    }
    return Summary(
      total: _executionItems.length,
      ac: ac,
      wa: wa,
      re: re,
      tle: tle,
    );
  }

  /// 统计信息 (例如: "AC: 5, WA: 1")
  String get summaryText {
    if (_executionItems.isEmpty) return "No cases";
    return summary.toString();
  }

  // --- Actions ---
  /// 检查测评是否可以开始
  /// 需要从其他 Provider 获取数据
  bool canStartJudge({
    required SourceProvider sourceProvider,
    required TestCasesProvider casesProvider,
    required RunConfigProvider configProvider,
  }) {
    final profile = configProvider.selectedProfile;
    if (profile == null) return false;

    if (!sourceProvider.hasContent) return false;

    final cases = casesProvider.pairedCases;
    if (cases.isEmpty) return false;

    return true;
  }

  /// 开始评测
  /// 需要从其他 Provider 获取数据
  Future<void> startJudge({
    required SourceProvider sourceProvider,
    required TestCasesProvider casesProvider,
    required RunConfigProvider configProvider,
  }) async {
    if (_isRunning) return; // 防止重复点击

    // 1. 基础校验
    final profile = configProvider.selectedProfile;
    if (profile == null) {
      _setError("No runner profile selected.");
      return;
    }

    // 确保有源码文件（如果是粘贴的代码，SourceProvider 会先保存临时文件）
    final sourcePath = await sourceProvider.getFilePath();
    if (sourcePath == null) {
      _setError("Source code not ready.");
      return;
    }

    final cases = casesProvider.pairedCases;
    if (cases.isEmpty) {
      _setError("No valid test cases found.");
      return;
    }

    // 2. 初始化状态
    _reset();
    _isRunning = true;

    // 构建初始列表
    _executionItems = cases
        .map((tc) => CaseExecutionState(testCase: tc))
        .toList();
    notifyListeners();

    // 3. 批量提交任务
    for (int i = 0; i < _executionItems.length; i++) {
      final item = _executionItems[i];
      final testCase = item.testCase;

      try {
        // 3.1 提交给 JobManager
        final jobId = _jobManager.submit(
          profile: profile,
          dynamicValues: configProvider.currentConfig,
          source: sourcePath,
          inputPath: testCase.inputPath!,
        );

        item.jobId = jobId;

        // 3.2 监听状态流
        final stream = _jobManager.watch(jobId);
        final sub = stream.listen(
          (runResult) async {
            // 实时更新状态 (Running 等)
            _updateItemFromRunResult(item, runResult);

            // 如果运行结束 (Success / Failed / Timeout)，进入评测阶段
            if (runResult.stat.isFinished) {
              await _performJudgement(item, runResult, testCase.expectPath!);
            }
            notifyListeners();
          },
          onError: (err) {
            item.status = .internalError;
            item.errorMessage = err.toString();
            notifyListeners();
          },
        );

        _subscriptions.add(sub);
      } catch (e) {
        item.status = .internalError;
        item.errorMessage = "Failed to submit: $e";
      }
    }

    // 监控是否所有任务都完成，用于将 _isRunning 置为 false
    // 这里简单处理：当 UI 刷新时，如果所有 item 都 finish 了，isRuning = false
    // 或者可以通过 JobManager 的 idle 回调，这里我们暂且手动检查
    _checkAllFinished();
    notifyListeners();
  }

  /// 取消所有
  Future<void> cancelAll() async {
    // 1. 告诉 JobManager 杀进程
    await _jobManager.cancelAll();

    // 2. 取消订阅，防止后续回调更新 UI
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    _subscriptions.clear();

    // 3. 将所有未完成的状态置为 Canceled
    for (final item in _executionItems) {
      if (item.status.isNotFinished) {
        item.status = .canceled;
      }
    }

    _isRunning = false;
    notifyListeners();
  }

  /// 清空列表（通常在重新开始前自动调用，也可以手动调用）
  void clear() {
    cancelAll(); // 确保先停止
    _executionItems.clear();
    notifyListeners();
  }

  // --- Internal Helpers ---

  void _reset() {
    // 取消旧订阅
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    _executionItems.clear();
    _isRunning = false;
  }

  /// 根据运行结果更新 Item 状态 (不包括比对)
  void _updateItemFromRunResult(CaseExecutionState item, RunResult result) {
    item.timeUsed = result.timeUsed;
    // 暂时没有内存数据的话，保持 null
    if (result.memoryUsedBytes != null) {
      item.memoryUsedBytes = result.memoryUsedBytes;
    }

    if (result.stat == RunStatus.running) {
      item.status = .running;
    } else if (result.stat == RunStatus.pending) {
      item.status = .pending;
    }
    // 其他 Finished 状态会在 _performJudgement 中处理
  }

  /// 执行比对逻辑
  Future<void> _performJudgement(
    CaseExecutionState item,
    RunResult runResult,
    String expectPath,
  ) async {
    try {
      // 调用 JudgerService
      final judgeResult = await _judgerService.judge(runResult, expectPath);

      item.status = judgeResult.status;
      if (judgeResult.message != null) {
        item.errorMessage = judgeResult.message;
      }
      item.diff = judgeResult.diff;

      // 如果是 TLE，通常 JobManager 返回的 timeUsed 是 limit，这里确保一下
      if (item.status == .timeLimitExceeded && item.timeUsed == null) {
        // 可以从配置里拿，或者保持 null
      }
    } catch (e) {
      item.status = .internalError;
      item.errorMessage = "Judgement failed: $e";
    }

    _checkAllFinished();
  }

  void _checkAllFinished() {
    final allDone = _executionItems.every((e) => e.status.isFinished);
    if (allDone && _isRunning) {
      _isRunning = false;
      // notifyListeners(); // 调用者通常会调
    }
  }

  void _setError(String msg) {
    // 可以加一个全局错误状态，或者弹 Toast，这里简单打印
    Log.w("Judge Error: $msg");
    _isRunning = false;
    notifyListeners();
  }

  @override
  void dispose() {
    cancelAll();
    super.dispose();
  }
}
