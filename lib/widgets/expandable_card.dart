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

  late AnimationController _breathingController;

  bool _isExpanded = false;

  @override
  bool get wantKeepAlive => _isExpanded;

  @override
  void initState() {
    // 1. 初始化展开动画控制器和动画
    super.initState();
    _expandController = AnimationController(
      duration: widget.expandAnimationDuration,
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeOut,
    );

    // 2. 初始化呼吸动画控制器（如果启用）
    _breathingController = AnimationController(
      duration: const Duration(milliseconds: 2000), // 呼吸周期
      vsync: this,
    );

    // 如果初始状态就需要呼吸，启动循环动画
    if (widget.isBreathing) {
      _breathingController.repeat(reverse: true);
    }
  }

  // [新增] 监听 widget 更新，控制呼吸动画的 启/停
  @override
  void didUpdateWidget(ExpandableCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isBreathing != oldWidget.isBreathing) {
      if (widget.isBreathing) {
        _breathingController.repeat(reverse: true);
      } else {
        _breathingController.stop();
        // 停止时重置为0，保证不呼吸时没有灰色叠加
        _breathingController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 200),
        );
      }
    }
  }

  @override
  void dispose() {
    _expandController.dispose();
    _breathingController.dispose();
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
      super.updateKeepAlive();
    });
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
            // 使用 TweenAnimationBuilder 来平滑过渡 titleBgColor
            // 因为 Material 没有直接的 Animated 版本，这是最灵活的方法。
            TweenAnimationBuilder<Color?>(
              tween: ColorTween(
                begin: widget.titleBgColor,
                end: widget.titleBgColor,
              ),
              duration: widget.colorAnimationDuration,
              curve: Curves.easeInOut,
              builder: (context, color, child) {
                // [新增] 第二层：AnimatedBuilder
                // 嵌套在 TweenBuilder 内部，负责在 titleBgColor 之上叠加呼吸效果
                return AnimatedBuilder(
                  animation: _breathingController,
                  builder: (context, _) {
                    final double curvedValue = Curves.easeInOutSine.transform(
                      _breathingController.value,
                    );

                    Color effectiveColor = widget.titleBgColor;

                    // [新增] 核心呼吸逻辑
                    // 仅当开启呼吸时，计算叠加色
                    if (widget.isBreathing) {
                      // 这里使用了 Colors.white (或者用浅灰 Colors.grey[200])
                      // 随着动画值 0.0 -> 1.0，透明度从 0 -> 0.4 变化
                      // 这样就在原色上“盖”了一层淡淡的白雾/灰雾，产生呼吸感
                      final overlayColor = Colors.grey.withValues(
                        alpha: 0.35 * curvedValue,
                      );

                      // alphaBlend 将 overlayColor 盖在 effectiveColor 上
                      effectiveColor = Color.alphaBlend(
                        overlayColor,
                        effectiveColor,
                      );
                    }

                    return Material(
                      color: effectiveColor, // 使用计算后的最终颜色
                      borderRadius: borderRadius,
                      clipBehavior: Clip.antiAlias,
                      child: child, // child 是 InkWell
                    );
                  },
                  child: child,
                );
              },
              child: InkWell(
                onTap: _toggleExpansion,
                borderRadius: borderRadius,
                child: Padding(
                  padding: widget.hasTitlePadding
                      ? .all(widget.borderRadius + 6.0)
                      : .zero,
                  child: widget.title,
                ),
              ),
            ),

            // --- 内容区域 ---
            SizeTransition(
              sizeFactor: _expandAnimation,
              axisAlignment: -1.0,
              child: Padding(
                padding: widget.hasChildPadding
                    ? .fromLTRB(
                        widget.borderRadius,
                        widget.borderRadius / 2.0,
                        widget.borderRadius,
                        widget.borderRadius,
                      )
                    : .zero,
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
