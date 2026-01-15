import 'package:clear_judge/models/diff/diff_result.dart';

import 'judge_status.dart';

/// 单个测试点的比对结果
class JudgeResult {
  final JudgeStatus status;

  /// 具体的错误信息或比对差异（用于展示在详情页）
  final String? message;

  /// 差异片段（可选，用于 Diff 展示）
  final DiffResult? diff;

  const JudgeResult({required this.status, this.message, this.diff});
}
