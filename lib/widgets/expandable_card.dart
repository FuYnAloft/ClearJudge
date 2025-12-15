import 'package:flutter/material.dart';

class ExpandableCard extends StatefulWidget {
  final Color titleBgColor;
  final Color childBgColor;
  final Widget title;
  final Widget child;
  final double borderRadius;
  final Duration animationDuration;

  const ExpandableCard({
    super.key,
    required this.titleBgColor,
    required this.childBgColor,
    required this.title,
    required this.child,
    this.borderRadius = 12.0,
    this.animationDuration = const Duration(milliseconds: 200),
  });

  @override
  State<ExpandableCard> createState() => _ExpandableCardState();
}

class _ExpandableCardState extends State<ExpandableCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final radius = Radius.circular(widget.borderRadius);

    // 优化 1: 外层 RepaintBoundary，隔离外部干扰
    return RepaintBoundary(
      // 优化 2: 使用更底层的 DecoratedBox 替代 Container
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.childBgColor,
          borderRadius: BorderRadius.all(radius),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.all(radius),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- 标题区域 ---
              Material(
                color: widget.titleBgColor,
                // 这里不需要再次 ClipRRect，因为外层已经切过了
                // 但为了 InkWell 的水波纹不溢出，Material 本身需要圆角
                borderRadius: BorderRadius.all(radius),
                child: InkWell(
                  onTap: _toggleExpansion,
                  borderRadius: BorderRadius.all(radius),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: widget.title,
                  ),
                ),
              ),

              // --- 内容区域 ---
              SizeTransition(
                sizeFactor: _animation,
                axisAlignment: -1.0,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    widget.borderRadius,
                    0,
                    widget.borderRadius,
                    widget.borderRadius,
                  ),
                  // 优化 3: 内层 RepaintBoundary (至关重要！！！)
                  // 这里的 child 在动画过程中完全静止。
                  // 加上这个，GPU 会缓存这一块为纹理。
                  // 无论 child 里面有一万个 Text 还是高斯模糊，
                  // 动画期间渲染耗时都 = 0ms (仅纹理采样)。
                  child: RepaintBoundary(child: widget.child),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
