import 'package:clear_judge/generated/l10n.dart';
import 'package:clear_judge/pages/bank_page.dart';
import 'package:clear_judge/pages/run_page.dart';
import 'package:clear_judge/pages/test1_page.dart';
import 'package:flutter/material.dart';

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
    var borderRadius = 12.0;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 0) {
            return Container(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Row(
                children: [
                  NavigationRail(
                    destinations: [
                      .new(
                        icon: Icon(Icons.directions_run_outlined),
                        selectedIcon: Icon(Icons.directions_run),
                        label: Text(S.of(context).run),
                      ),
                      .new(
                        icon: Icon(Icons.library_books_outlined),
                        selectedIcon: Icon(Icons.library_books),
                        label: Text(S.of(context).bank),
                      ),
                      .new(
                        icon: Icon(Icons.science_outlined),
                        selectedIcon: Icon(Icons.science),
                        label: Text('Test1'),
                      ),
                    ],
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
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: .horizontal(
                          left: .circular(borderRadius),
                        ),
                      ),
                      child: page,
                    ),
                  ),
                ],
              ),
            );
          } else {
            // TODO: bottom navigation bar
            return Text('214');
          }
        },
      ),
    );
  }
}
