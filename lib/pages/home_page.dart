import 'package:flutter/material.dart';
import 'bank_page.dart';
import 'run_page.dart';
import 'test1_page.dart';
import '../navigation/nav_config.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  var selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    Widget page = switch (selectedIndex) {
      0 => const RunPage(),
      1 => const BankPage(),
      2 => const Test1Page(),
      _ => const Center(child: Text('404')),
    };
    var borderRadius = 24.0;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            return Container(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Row(
                children: [
                  NavigationRail(
                    // 使用统一配置生成 destinations（支持本地化）
                    destinations: navEntries
                        .map(
                          (e) => NavigationRailDestination(
                            icon: Icon(e.icon),
                            selectedIcon: Icon(e.activeIcon),
                            label: Text(e.label(context)),
                          ),
                        )
                        .toList(),
                    selectedIndex: selectedIndex,
                    onDestinationSelected: (value) {
                      setState(() {
                        selectedIndex = value;
                      });
                    },
                    labelType: .all,
                    useIndicator: true,
                    groupAlignment: -0.2,
                    backgroundColor: Colors.transparent,
                    indicatorColor: Theme.of(
                      context,
                    ).colorScheme.primaryFixedDim,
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
            return Column(
              children: [
                Expanded(child: page),
                SafeArea(
                  top: false,
                  child: BottomNavigationBar(
                    currentIndex: selectedIndex,
                    onTap: (value) {
                      setState(() {
                        selectedIndex = value;
                      });
                    },
                    type: BottomNavigationBarType.fixed,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    elevation: 0,
                    // 使用统一配置生成 BottomNavigationBar items
                    items: navEntries
                        .map(
                          (e) => BottomNavigationBarItem(
                            icon: Icon(e.icon),
                            activeIcon: Icon(e.activeIcon),
                            label: e.label(context),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}
