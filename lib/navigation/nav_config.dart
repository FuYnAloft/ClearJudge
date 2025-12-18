import 'package:clear_judge/generated/l10n.dart';
import 'package:flutter/material.dart';

class NavEntry {
  final String Function(BuildContext) label;
  final IconData icon;
  final IconData activeIcon;
  const NavEntry(this.label, this.icon, this.activeIcon);
}

const List<NavEntry> navEntriesConst = [
  // 标签使用函数以便在运行时通过 BuildContext 获取本地化字符串
  NavEntry(_runLabel, Icons.play_arrow_outlined, Icons.play_arrow_rounded),
  NavEntry(_bankLabel, Icons.library_books_outlined, Icons.library_books),
  NavEntry(_test1Label, Icons.science_outlined, Icons.science),
];

// helper functions (must be top-level const-compatible wrappers)
String _runLabel(BuildContext context) => S.of(context).run;
String _bankLabel(BuildContext context) => S.of(context).bank;
String _test1Label(BuildContext context) => 'Test1';

// 导出一个方便使用的 getter（可以直接使用 navEntriesConst）
List<NavEntry> get navEntries => navEntriesConst;
