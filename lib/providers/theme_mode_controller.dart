import 'package:flutter/material.dart';

class ThemeModeController extends ChangeNotifier {
  ThemeModeController([ThemeMode initial = .system]) : _mode = initial;

  ThemeMode _mode;
  ThemeMode get mode => _mode;

  void nextMode() {
    _mode = switch (_mode) {
      .light => .dark,
      .dark => .system,
      .system => .light,
    };
    notifyListeners();
  }

  void setMode(ThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }
}
