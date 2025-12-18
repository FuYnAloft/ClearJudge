import 'package:flutter/material.dart';

class ExpandableCard extends StatefulWidget {
  final Widget title;
  final Widget child;
  final Color titleBgColor;
  final Color childBgColor;
  final double borderRadius;
  final bool hasTitlePadding;
  final bool hasChildPadding;
  final Duration expandAnimationDuration;
  final Duration colorAnimationDuration;
  final bool isBreathing;

  const ExpandableCard({
    super.key,
    required this.title,
    required this.child,
    this.titleBgColor = Colors.white,
    this.childBgColor = Colors.white,
    this.borderRadius = 12.0,
    this.hasTitlePadding = true,
    this.hasChildPadding = true,
    this.expandAnimationDuration = const Duration(milliseconds: 200),
    this.colorAnimationDuration = const Duration(milliseconds: 300),
    this.isBreathing = false,
  });

  @override
  State<ExpandableCard> createState() => _ExpandableCardState();
}

class _ExpandableCardState extends State<ExpandableCard>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late AnimationController _expandController;
  late Animation<double> _expandAnimation;

  // 改为可空，按需创建/释放，避免长期持有导致无谓的重绘/CPU 占用
  AnimationController? _breathingController;

  bool _isExpanded = false;

  @override
  bool get wantKeepAlive => _isExpanded;

  @override
  void initState() {
    super.initState();
    // 1. 初始化展开动画控制器和动画
    _expandController = AnimationController(
      duration: widget.expandAnimationDuration,
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeOut,
    );

    // 2. 仅在需要呼吸效果时初始化呼吸控制器（按需）
    if (widget.isBreathing) {
      _breathingController = AnimationController(
        duration: const Duration(milliseconds: 2000),
        vsync: this,
      )..repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(ExpandableCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 处理呼吸控制器的动态创建与释放，避免一直存在的监听器
    if (widget.isBreathing != oldWidget.isBreathing) {
      if (widget.isBreathing) {
        // 从无到有：创建并启动
        _breathingController ??= AnimationController(
          duration: const Duration(milliseconds: 2000),
          vsync: this,
        )..repeat(reverse: true);
      } else {
        // 从有到无：停止并释放
        _breathingController?.stop();
        _breathingController?.dispose();
        _breathingController = null;
      }
    }
  }

  @override
  void dispose() {
    _expandController.dispose();
    _breathingController?.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    });
    // updateKeepAlive 可能会触发状态变更，实现上在 setState 之后调用比较稳妥
    super.updateKeepAlive();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final radius = Radius.circular(widget.borderRadius);
    final borderRadius = BorderRadius.all(radius);

    return AnimatedContainer(
      duration: widget.colorAnimationDuration,
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: widget.childBgColor,
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- 标题区域 ---
            // 优化：当不需要呼吸效果时，使用 AnimatedContainer 做颜色过渡；
            // 当需要呼吸效果时，使用单个 AnimatedBuilder 做叠加颜色计算（减少嵌套重绘）。
            (() {
              final InkWell ink = InkWell(
                onTap: _toggleExpansion,
                borderRadius: borderRadius,
                child: Padding(
                  padding: widget.hasTitlePadding
                      ? EdgeInsets.all(widget.borderRadius + 6.0)
                      : EdgeInsets.zero,
                  child: widget.title,
                ),
              );

              if (_breathingController != null) {
                // 有呼吸效果：使用 AnimatedBuilder（只监听呼吸控制器）
                return AnimatedBuilder(
                  animation: _breathingController!,
                  builder: (context, _) {
                    final double curvedValue = Curves.easeInOutSine.transform(
                      _breathingController!.value,
                    );

                    // 叠加的覆盖色，透明度随动画变化（0 -> 0.35）
                    final overlayColor = Colors.grey.withValues(
                      alpha: 0.35 * curvedValue,
                    );

                    // 将覆盖色盖在 base color 上
                    final effectiveColor = Color.alphaBlend(
                      overlayColor,
                      widget.titleBgColor,
                    );

                    return Material(
                      color: effectiveColor,
                      borderRadius: borderRadius,
                      clipBehavior: Clip.antiAlias,
                      child: ink,
                    );
                  },
                );
              } else {
                // 无呼吸效果：只需平滑过渡标题背景色（AnimatedContainer）
                return AnimatedContainer(
                  duration: widget.colorAnimationDuration,
                  curve: Curves.easeInOut,
                  color: widget.titleBgColor,
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: borderRadius,
                    clipBehavior: Clip.antiAlias,
                    child: ink,
                  ),
                );
              }
            }()),

            // --- 内容区域 ---
            SizeTransition(
              sizeFactor: _expandAnimation,
              axisAlignment: -1.0,
              child: Padding(
                padding: widget.hasChildPadding
                    ? EdgeInsets.fromLTRB(
                        widget.borderRadius,
                        widget.borderRadius / 2.0,
                        widget.borderRadius,
                        widget.borderRadius,
                      )
                    : EdgeInsets.zero,
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
