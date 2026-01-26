import 'dart:async';

import 'package:clear_judge/generated/l10n.dart';
import 'package:clear_judge/themes/judge_result_colors.dart';
import 'package:clear_judge/widgets/multi_segment_progress.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/judge_execution_provider.dart';
import '../providers/run_config_provider.dart';
import '../providers/source_provider.dart';
import '../providers/test_cases_provider.dart';

// --- Action Bar 左侧的提示文本 ---
class SummaryText extends StatelessWidget {
  const SummaryText({super.key});

  (String hint, String detail) getSummary(BuildContext context) {
    final s = S.of(context);
    final isRunning = context.select<JudgeExecutionProvider, bool>(
      (p) => p.isRunning,
    );
    if (isRunning) {
      final finished = context.select<JudgeExecutionProvider, int>(
        (p) => p.finishedCount,
      );
      final total = context.select<JudgeExecutionProvider, int>(
        (p) => p.casesCount,
      );
      return (s.summaryJudging, s.summaryJudgingDetail(finished, total));
    }

    final sourceOk = context.select<SourceProvider, bool>((p) => p.hasContent);
    if (!sourceOk) {
      return (s.summaryNotReady, s.summaryNotReadyNoSourceDetail);
    }

    final configOk = context.select<RunConfigProvider, bool>(
      (p) => p.selectedProfile != null,
    );
    if (!configOk) {
      return (s.summaryNotReady, s.summaryNotReadyNoConfigDetail);
    }

    final casesOk = context.select<TestCasesProvider, bool>(
      (p) => p.pairedCases.isNotEmpty,
    );
    if (!casesOk) {
      return (s.summaryNotReady, s.summaryNotReadyNoCasesDetail);
    }

    final isFinished = context.select<JudgeExecutionProvider, bool>(
      (p) => p.casesCount > 0,
    );
    if (isFinished) {
      final summary = context.select<JudgeExecutionProvider, Summary>(
        (p) => p.summary,
      );
      final accepted = summary.ac;
      final total = summary.total;
      return (s.summaryCompleted, s.summaryCompletedDetail(accepted, total));
    }

    final casesPaired = context.select<TestCasesProvider, int>(
      (p) => p.pairedCases.length,
    );
    return (s.summaryReady, s.summaryReadyDetail(casesPaired));
  }

  @override
  Widget build(BuildContext context) {
    final (hint, detail) = getSummary(context);
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          hint,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: colorScheme.secondary,
            fontWeight: FontWeight.bold,
          ),
          overflow: .ellipsis,
        ),
        Text(
          detail,
          style: Theme.of(context).textTheme.labelLarge,
          overflow: .ellipsis,
        ),
      ],
    );
  }
}

// --- Action Bar 右侧的运行按钮 ---
class RunButton extends StatelessWidget {
  const RunButton({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    // 获取每个provider的准备状态
    final sourceOk = context.select<SourceProvider, bool>((p) => p.hasContent);
    final casesOk = context.select<TestCasesProvider, bool>(
      (p) => p.pairedCases.isNotEmpty,
    );
    final configOk = context.select<RunConfigProvider, bool>(
      (p) => p.selectedProfile != null,
    );
    final canRun = sourceOk && casesOk && configOk;

    final isRunning = context.select<JudgeExecutionProvider, bool>(
      (p) => p.isRunning,
    );
    final judgeProvider = context.read<JudgeExecutionProvider>();
    return FilledButton.icon(
      onPressed: isRunning
          ? () => judgeProvider.cancelAll()
          : canRun
          ? () {
              unawaited(
                judgeProvider.startJudge(
                  sourceProvider: context.read<SourceProvider>(),
                  casesProvider: context.read<TestCasesProvider>(),
                  configProvider: context.read<RunConfigProvider>(),
                ),
              );
            }
          : null,
      icon: Icon(isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded),
      label: Text(isRunning ? s.btnStopJudge : s.btnRunJudge),
    );
  }
}

// --- Action Bar 右侧的清除按钮 ---
class ClearButton extends StatelessWidget {
  const ClearButton({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final canClear = context.select<JudgeExecutionProvider, bool>(
      (p) => p.items.isNotEmpty && !p.isRunning,
    );
    if (canClear) {
      return FilledButton.icon(
        onPressed: () {
          context.read<JudgeExecutionProvider>().clear();
        },
        icon: const Icon(Icons.delete_outline_rounded),
        label: Text(s.btnClear),
      );
    }
    return SizedBox.shrink();
  }
}

// --- Action Bar 底部的进度条 ---
class SummaryIndicator extends StatelessWidget {
  const SummaryIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final judgeColors = Theme.of(context).extension<JudgeResultColors>()!;
    final summay = context.select<JudgeExecutionProvider, Summary>(
      (p) => p.summary,
    );
    return MultiSegmentProgress(
      animationCurve: Curves.easeOut,
      animationDuration: Duration(milliseconds: 400),
      total: summay.total, // MultiSegmentProgress里面会处理 total 为 0 的情况
      segments: [
        .new(value: summay.ac, color: judgeColors.accepted),
        .new(value: summay.wa, color: judgeColors.wrongAnswer),
        .new(value: summay.tle, color: judgeColors.timeLimitExceeded),
        .new(value: summay.re, color: judgeColors.runtimeError),
      ],
    );
  }
}
