import 'package:flutter/material.dart';

class ControlCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  // 新增参数
  final List<Widget> actions; // 标题栏右侧组件
  final Widget? footer; // 底部组件
  final double headerHeight; // 标题栏高度
  final double footerHeight; // 底部高度

  const ControlCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.actions = const [],
    this.footer,
    this.headerHeight = 40.0,
    this.footerHeight = 36.0,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FocusTraversalGroup(
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        color: colorScheme.surfaceContainer,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Header ---
            SizedBox(
              height: headerHeight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
                child: Row(
                  children: [
                    Icon(icon, size: 18, color: colorScheme.primary),
                    const SizedBox(width: 8),
                    // 标题区域：占满剩余空间，支持省略号
                    Expanded(
                      child: Text(
                        title.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    // Actions 区域
                    if (actions.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: actions.indexed.expand((entry) {
                          final (index, widget) = entry;
                          return [
                            if (index > 0)
                              const VerticalDivider(
                                width: 4,
                                indent: 6,
                                endIndent: 6,
                              ),
                            widget,
                          ];
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),

            const Divider(height: 1),

            // --- Body ---
            Expanded(
              child: Material(color: colorScheme.surface, child: child),
            ),

            // --- Footer ---
            if (footer != null) ...[
              const Divider(height: 1),
              Container(
                height: footerHeight,
                alignment: Alignment.centerLeft,
                child: footer,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
