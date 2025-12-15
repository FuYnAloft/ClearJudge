import 'package:clear_judge/pages/bank_page.dart';
import 'package:clear_judge/pages/run_page.dart';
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
      _ => const Center(child: Text('404')),
    };
    var borderRadius = 18.0;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 0) {
            return Row(
              children: [
                NavigationRail(
                  destinations: [
                    .new(
                      icon: Icon(Icons.directions_run_outlined),
                      selectedIcon: Icon(Icons.directions_run),
                      label: Text('Run'),
                    ),
                    .new(
                      icon: Icon(Icons.library_books_outlined),
                      selectedIcon: Icon(Icons.library_books),
                      label: Text('Bank'),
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
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.tertiaryContainer,
                      borderRadius: .horizontal(
                        left: Radius.circular(borderRadius),
                      ),
                    ),
                    padding: .only(left: borderRadius),
                    child: page,
                  ),
                ),
              ],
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
