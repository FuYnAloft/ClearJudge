import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController();

  Color _seedColor = const Color(0xFF5C00FF);
  ThemeMode _mode = .light;

  Color get seedColor => _seedColor;
  ThemeMode get mode => _mode;

  SharedPreferences? prefs;

  void load() async {
    prefs ??= await SharedPreferences.getInstance();
    final modeIndex = prefs?.getInt('theme_mode') ?? 1;
    _mode = ThemeMode.values[modeIndex];
    final seedColorValue = prefs?.getInt('seed_color') ?? 0xFF5C00FF;
    _seedColor = Color(seedColorValue);
    notifyListeners();
  }

  void _save() async {
    await prefs?.setInt('theme_mode', _mode.index);
    await prefs?.setInt('seed_color', _seedColor.toARGB32());
  }

  void save() {
    EasyDebounce.debounce('theme_save', Duration(seconds: 1), _save);
  }

  @override
  void notifyListeners() {
    save();
    super.notifyListeners();
  }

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

  void setSeedColor(Color seedColor) {
    if (seedColor == _seedColor) return;
    _seedColor = seedColor;
    notifyListeners();
  }
}
