import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clear_judge/models/runner_defs.dart';

class GlobalSettingsProvider extends ChangeNotifier {
  // 所有的配置档案
  List<RunnerProfile> _profiles = [];

  List<RunnerProfile> get profiles => UnmodifiableListView(_profiles);

  GlobalSettingsProvider();

  void addProfile(RunnerType type, String name, String base) {
    _profiles.add(
      RunnerProfile(id: const Uuid().v4(), name: name, type: type, base: base),
    );
    notifyListeners();
  }

  // TODO: 给修改范围更少的方法
  void updateProfile(String id, RunnerProfile newProfile) {
    final index = _profiles.indexWhere((p) => p.id == id);
    if (index != -1) {
      _profiles[index] = newProfile;
      notifyListeners();
    }
  }

  void removeProfile(String id) {
    _profiles.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  Future<void> loadFromFile([String? filePath]) async {
    _profiles = [
      RunnerProfile(
        id: 'python_local_default',
        name: 'Default Local (Python)',
        type: RunnerType.local,
        base: r'python',
        staticConfig: {'args_string': r'"$Source$"'},
      ),
    ];
    notifyListeners();
  }

  Future<void> saveToFile([String? filePath]) async {
    //TODO: implement saveToFile
    throw UnimplementedError();
  }
}
