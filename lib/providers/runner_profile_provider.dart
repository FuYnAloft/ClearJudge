import 'dart:collection';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clear_judge/models/runner_defs.dart';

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
        staticConfig: {'args_string': r'"$Source$" $Extra$'},
      ),
      RunnerProfile(
        id: 'executable',
        name: 'Executable File',
        type: .local,
        base: r'$Source$',
        staticConfig: {'args_string': r'$Extra$'},
      ),
      if (Platform.isWindows)
        RunnerProfile(
          id: 'shell_command_cmd',
          name: 'cmd (Shell command)',
          type: .local,
          base: 'cmd',
          staticConfig: {'args_string': r"/c $Extra$"},
        ),
      if (Platform.isLinux || Platform.isMacOS)
        RunnerProfile(
          id: 'shell_command_bash',
          name: 'bash (Shell command)',
          type: .local,
          base: 'bash',
          staticConfig: {'args_string': r"-c '$Extra$'"},
        ),
    ];
    notifyListeners();
  }

  Future<void> saveToFile([String? filePath]) async {
    //TODO: implement saveToFile
    throw UnimplementedError();
  }
}
