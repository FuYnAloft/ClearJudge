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
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isExpanded = false;

  @override
  bool get wantKeepAlive => _isExpanded;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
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
      super.updateKeepAlive();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final radius = Radius.circular(widget.borderRadius);
    final borderRadius = BorderRadius.all(radius);

    // 重新将整个组件的背景色/圆角/阴影处理统一交给最外层的 Card/Container
    return Container(
      // 使用 Container 替代 Card，以便更好地控制背景色和圆角，同时简化结构
      decoration: BoxDecoration(
        color: widget.childBgColor, // 整个卡片的背景色，由 childBgColor 填充
        borderRadius: borderRadius,
        boxShadow: [
          // 添加一个简单的阴影来模拟 Card 的效果
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      margin: EdgeInsets.zero,
      // 使用 ClipRRect 裁剪整个卡片内容
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- 标题区域：使用 Material 和 InkWell ---
            // Material 负责标题背景色和绘制水波纹
            Material(
              color: widget.titleBgColor,
              // 关键：为了让标题区域始终保持圆角，我们将 Material 的 borderRadius 设置为整个卡片的 borderRadius。
              // **但这会导致标题区域的背景色覆盖内容区域的顶部圆角。**
              // 更好的方法是只在标题区域收起时显示底部圆角，展开时隐藏底部圆角。
              // 如果坚持始终圆角，则必须接受标题区域会“浮动”于内容之上的视觉效果。
              // 鉴于您希望它“像一开始一样”，我们让它始终圆角：
              borderRadius: borderRadius,
              child: InkWell(
                onTap: _toggleExpansion,
                borderRadius: borderRadius, // InkWell 也要设置圆角
                child: Padding(
                  padding: EdgeInsets.all(widget.borderRadius + 6.0),
                  child: widget.title,
                ),
              ),
            ),

            // --- 内容区域 ---
            SizeTransition(
              sizeFactor: _animation,
              axisAlignment: -1.0,
              child: Padding(
                // 调整内边距，确保内容不会被标题区域的圆角裁剪。
                // 如果标题是圆角，内容会从标题圆角的底部开始。
                padding: EdgeInsets.fromLTRB(
                  widget.borderRadius,
                  // 当标题是圆角时，需要额外的顶部内边距
                  widget.borderRadius / 2.0, // 稍微向下推一点
                  widget.borderRadius,
                  widget.borderRadius,
                ),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
