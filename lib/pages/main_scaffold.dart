import 'package:clear_judge/widgets/theme_mode_toggle_button.dart';
import 'package:flutter/material.dart';
import 'run/run_page.dart';
import 'bank_page.dart';
import '../navigation/nav_config.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  var selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    Widget page = switch (selectedIndex) {
      0 => const RunPage(),
      1 => const BankPage(),
      _ => const Center(child: Text('404')),
    };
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
