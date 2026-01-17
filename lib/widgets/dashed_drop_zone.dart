import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:desktop_drop/desktop_drop.dart';

class DashedDropZone extends StatefulWidget {
  final Widget child;

  /// 接收到文件时的回调
  final void Function(DropDoneDetails) onDragDone;

  /// 可选：拖拽进入
  final void Function(DropEventDetails)? onDragEntered;

  /// 可选：拖拽离开
  final void Function(DropEventDetails)? onDragExited;

  // --- 样式参数 ---
  final Color? dashColor;
  final double strokeWidth;
  final double dashGap;
  final double dashLength;
  final BorderRadius borderRadius;

  const DashedDropZone({
    super.key,
    required this.child,
    required this.onDragDone,
    this.onDragEntered,
    this.onDragExited,
    this.dashColor,
    this.strokeWidth = 3.0,
    this.dashGap = 5.0,
    this.dashLength = 10.0,
    this.borderRadius = const .all(Radius.circular(12)),
  });

  @override
  State<DashedDropZone> createState() => _DashedDropZoneState();
}

class _DashedDropZoneState extends State<DashedDropZone> {
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    final Color dashColor =
        widget.dashColor ?? Theme.of(context).colorScheme.primary;

    return DropTarget(
      // --- 事件处理 ---
      onDragEntered: (details) {
        setState(() => _isDragging = true);
        widget.onDragEntered?.call(details);
      },
      onDragExited: (details) {
        setState(() => _isDragging = false);
        widget.onDragExited?.call(details);
      },
      onDragDone: (details) {
        setState(() => _isDragging = false);
        widget.onDragDone(details);
      },
      // --- 布局结构 ---
      child: Stack(
        // 关键点：passthrough 允许 Stack 将父级的约束直接传递给非定位的子组件
        // 确保 InkWell 能充满整个区域
        fit: StackFit.passthrough,
        children: [
          // 1. 底层：你的实际内容 (InkWell 等)
          widget.child,

          // 2. 顶层：虚线框 (仅拖拽时显示)
          if (_isDragging)
            Positioned.fill(
              // 关键点：IgnorePointer 确保这个覆盖层永远不会拦截点击事件
              // 虽然拖拽时不能点击，但这是一种安全的防御性编程
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _DashedRectPainter(
                    color: dashColor,
                    strokeWidth: widget.strokeWidth,
                    gap: widget.dashGap,
                    dash: widget.dashLength,
                    borderRadius: widget.borderRadius,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 绘制圆角虚线的 Painter (逻辑保持不变)
class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dash;
  final BorderRadius borderRadius;

  _DashedRectPainter({
    required this.color,
    required this.strokeWidth,
    required this.gap,
    required this.dash,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    // 计算内缩量：确保边框画在控件内部，而不是骑在边缘上
    final double inset = strokeWidth / 2;
    final Rect rect = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset,
    );
    final RRect rrect = borderRadius.toRRect(rect);

    final Path path = Path()..addRRect(rrect);

    // 简单的虚线路径计算
    final Path dashedPath = Path();
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        dashedPath.addPath(
          metric.extractPath(distance, distance + dash),
          Offset.zero,
        );
        distance += dash + gap;
      }
    }

    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.borderRadius != borderRadius;
  }
}
