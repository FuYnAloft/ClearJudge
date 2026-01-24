import 'dart:collection';

import 'package:clear_judge/models/runner_defs.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class RunnerProfileProvider extends ChangeNotifier {
  // 所有的配置档案
  List<RunnerProfile> _profiles = [];

  List<RunnerProfile> get profiles => UnmodifiableListView(_profiles);

  RunnerProfileProvider();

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
    // TODO: 实现真正的从文件加载逻辑
    _profiles = [
      RunnerProfile(
        id: 'python_local_default',
        name: 'Python',
        type: .local,
        base: 'python',
        staticConfig: {
          'command_string': r'python "$Source$" $Extra$',
          'run_in_shell': false,
        },
      ),
      RunnerProfile(
        id: 'executable',
        name: 'Executable File',
        type: .local,
        base: 'executable',
        staticConfig: {
          'command_string': r'"$Source$" $Extra$',
          'run_in_shell': false,
        },
      ),
      RunnerProfile(
        id: 'shell_command',
        name: 'Shell Command',
        type: .local,
        base: 'shell',
        staticConfig: {'command_string': r'$Extra$', 'run_in_shell': true},
      ),
    ];
    notifyListeners();
  }

  Future<void> saveToFile([String? filePath]) async {
    //TODO: implement saveToFile
    throw UnimplementedError();
  }
}
