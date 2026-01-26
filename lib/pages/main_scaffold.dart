import 'package:clear_judge/pages/setting_page.dart';
import 'package:clear_judge/widgets/theme_mode_toggle_button.dart';
import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../navigation/nav_config.dart';
import 'bank_page.dart';
import 'run/run_page.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  static const pages = [RunPage(), BankPage()];
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final Widget page = selectedIndex < pages.length
        ? pages[selectedIndex]
        : Center(child: Text('404'));
    final borderRadius = 24.0;
    final isDesktopLayout = MediaQuery.of(context).size.width > 600;
    return Scaffold(
      bottomNavigationBar: isDesktopLayout
          ? null
          : NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (value) {
                setState(() {
                  selectedIndex = value;
                });
              },
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              elevation: 0,
              indicatorColor: Theme.of(context).colorScheme.inversePrimary,
              labelBehavior: .alwaysShow,
              destinations: navEntries
                  .map(
                    (e) => NavigationDestination(
                      icon: Icon(e.icon),
                      selectedIcon: Icon(e.activeIcon),
                      label: e.label(context),
                    ),
                  )
                  .toList(),
            ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (isDesktopLayout) {
            return Container(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              child: Row(
                children: [
                  FocusTraversalGroup(
                    child: NavigationRail(
                      leading: Padding(
                        padding: const .only(top: 50),
                        child: ThemeModeToggleButton(),
                      ),
                      // 使用统一配置生成 destinations（支持本地化）
                      selectedIndex: selectedIndex,
                      destinations: navEntries
                          .map(
                            (e) => NavigationRailDestination(
                              icon: Icon(e.icon),
                              selectedIcon: Icon(e.activeIcon),
                              label: Text(e.label(context)),
                            ),
                          )
                          .toList(),
                      onDestinationSelected: (value) {
                        setState(() {
                          selectedIndex = value;
                        });
                      },
                      trailing: Padding(
                        padding: const .only(bottom: 12),
                        child: _BottomRailActionItem(
                          icon: Icons.settings,
                          label: S.of(context).pageSettingTitle,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (BuildContext context) =>
                                  const SettingPage(),
                            ),
                          ),
                        ),
                      ),
                      trailingAtBottom: true,
                      labelType: .all,
                      useIndicator: true,
                      groupAlignment: -0.3,
                      backgroundColor: Colors.transparent,
                      indicatorColor: Theme.of(
                        context,
                      ).colorScheme.inversePrimary,
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(borderRadius),
                      ),
                      child: Container(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: page,
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else {
            // bottom navigation bar for small screens
            return page;
          }
        },
      ),
    );
  }
}

class _BottomRailActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BottomRailActionItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // 获取当前主题，以便样式能与 NavigationRail 保持一致
    final theme = Theme.of(context);
    final navigationRailTheme = theme.navigationRailTheme;

    // 使用主题中为“未选中”项定义的颜色和样式
    final Color iconColor =
        navigationRailTheme.unselectedIconTheme?.color ??
        theme.colorScheme.onSurface;
    final TextStyle labelTextStyle =
        navigationRailTheme.unselectedLabelTextStyle ??
        theme.textTheme.bodySmall!;

    // 整个 Widget 的垂直布局
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 这个 ClipRRect 和 InkWell 的组合用于创建胶囊状的点击效果
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(16)), // 胶囊半径
            child: InkWell(
              onTap: onTap,
              customBorder: const StadiumBorder(), // 将水波纹限制为胶囊形状
              child: Container(
                width: 56, // 模拟 NavigationRailDestination 指示器的默认宽度
                height: 32, // 模拟 NavigationRailDestination 指示器的默认高度
                alignment: Alignment.center,
                child: Icon(icon, color: iconColor),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: labelTextStyle),
        ],
      ),
    );
  }
}
