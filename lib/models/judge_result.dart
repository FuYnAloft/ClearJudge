import 'judge_status.dart';

/// 单个测试点的比对结果
class JudgeResult {
  final JudgeStatus status;

  /// 具体的错误信息或比对差异（用于展示在详情页）
  final String? message;

  /// 差异片段（可选，用于 Diff 展示）
  final String? diff; // TODO: 未来可扩展为更复杂的结构

  const JudgeResult({required this.status, this.message, this.diff});

  /// 快速构造工厂
  factory JudgeResult.ac() => const JudgeResult(status: JudgeStatus.accepted);

  factory JudgeResult.wa({String? msg}) => JudgeResult(
    status: JudgeStatus.wrongAnswer,
    message: msg ?? "Output mismatch",
  );
}
