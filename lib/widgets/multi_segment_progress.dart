import 'package:flutter/material.dart';

/// 单个分段的数据模型
class ProgressSegment {
  final num value;
  final Color color;

  const ProgressSegment({required this.value, required this.color});
}

/// 多段方块进度条 Widget
class MultiSegmentProgress extends StatelessWidget {
  /// 进度条的总度量值 (分母)
  final num total;

  /// 每一项的颜色和度量值 (分子列表)
  final List<ProgressSegment> segments;

  /// 背景色
  /// 如果不传，则按顺序尝试获取：
  /// 1. ProgressIndicatorTheme.of(context).linearTrackColor
  /// 2. ColorScheme.of(context).surfaceContainerHighest (Material 3 标准)
  final Color? backgroundColor;

  /// 进度条高度，默认为 4.0 (和原生 LinearProgressIndicator 一致)
  final double height;

  /// 动画时长
  final Duration animationDuration;

  /// 动画曲线
  final Curve animationCurve;

  const MultiSegmentProgress({
    super.key,
    required this.total,
    required this.segments,
    this.backgroundColor,
    this.height = 4.0,
    this.animationDuration = const Duration(milliseconds: 300),
    this.animationCurve = Curves.easeInOut,
  });

  @override
  Widget build(BuildContext context) {
    // 确定背景色逻辑
    final Color effectiveBackgroundColor =
        backgroundColor ??
        ProgressIndicatorTheme.of(context).linearTrackColor ??
        Theme.of(context).colorScheme.surfaceContainerHighest;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth;

        // 防止 total 为 0 导致除零异常
        final num safeTotal = total > 0 ? total : 1.0;

        return Container(
          height: height,
          width: maxWidth,
          // 背景色容器 (代表"剩下"的部分)
          color: effectiveBackgroundColor,
          // 使用 Stack 或 Row 均可，Row 更适合这种互斥的段落
          child: Row(
            children: segments.map((segment) {
              // 计算当前段在总宽度中的像素占比
              // clamp 确保不会超过总长度（可选）
              final num ratio = (segment.value / safeTotal).clamp(0.0, 1.0);
              final double segmentWidth = maxWidth * ratio;

              return AnimatedContainer(
                duration: animationDuration,
                curve: animationCurve,
                width: segmentWidth,
                height: height,
                color: segment.color,
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
