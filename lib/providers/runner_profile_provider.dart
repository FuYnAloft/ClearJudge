import 'dart:collection';

import 'package:clear_judge/mixins/config_persistence_mixin.dart';
import 'package:clear_judge/models/runner_defs.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class RunnerProfileProvider extends ChangeNotifier with ConfigPersistenceMixin {
  // 所有的配置档案
  List<RunnerProfile> _profiles = [];

  List<RunnerProfile> get profiles => UnmodifiableListView(_profiles);

  RunnerProfileProvider();

  // 实现 ConfigPersistenceMixin 的抽象方法
  @override
  String get configName => 'runner_profiles';

  @override
  void loads(dynamic jsonData) {
    if (jsonData is! Map<String, dynamic>) {
      throw FormatException('Invalid JSON format for runner profiles');
    }

    final profilesList = jsonData['profiles'] as List<dynamic>?;
    if (profilesList == null) {
      throw FormatException('Missing profiles field');
    }

    _profiles = profilesList
        .map((item) => RunnerProfile.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  dynamic dumps() {
    return {'profiles': _profiles.map((profile) => profile.toJson()).toList()};
  }

  @override
  void loadDefaultConfig(bool isError) {
    _profiles = [
      RunnerProfile(
        id: 'python_local_default',
        name: 'Python',
        type: RunnerType.local,
        base: 'python',
        staticConfig: {
          'command_string': r'python "$Source$" $Extra$',
          'run_in_shell': false,
        },
      ),
      RunnerProfile(
        id: 'executable',
        name: 'Executable File',
        type: RunnerType.local,
        base: 'executable',
        staticConfig: {
          'command_string': r'"$Source$" $Extra$',
          'run_in_shell': false,
        },
      ),
      RunnerProfile(
        id: 'shell_command',
        name: 'Shell Command',
        type: RunnerType.local,
        base: 'shell',
        staticConfig: {'command_string': r'$Extra$', 'run_in_shell': true},
      ),
    ];
  }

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
}
