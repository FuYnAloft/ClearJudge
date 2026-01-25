import 'package:clear_judge/models/runner_defs.dart';
import 'package:clear_judge/services/job_manager.dart';
import 'package:flutter/material.dart';

import '../../../providers/runner_profile_provider.dart';

class RunConfigProvider extends ChangeNotifier {
  final RunnerProfileProvider _settingsProvider;
  final JobManager _jobManager;

  // 当前选中的 Profile ID
  String? _selectedProfileId;

  // 当前运行页表单的值 { "time_limit": 2000, "extra_args": "-O2" }
  final Map<String, dynamic> _dynamicValues = {};

  // 当前页面需要渲染的字段列表
  List<RunnerField> _currentFields = [];

  bool _isLoadingFields = false;

  bool get isLoadingFields => _isLoadingFields;

  RunConfigProvider(this._settingsProvider, this._jobManager) {
    // 默认选中第一个
    if (_settingsProvider.profiles.isNotEmpty) {
      selectProfile(_settingsProvider.profiles.first.id);
    }
  }

  // 当RunnerProfileProvider更新配置的时候触发
  void updateDependency(RunnerProfileProvider newSettings) {
    final profiles = newSettings.profiles;

    // 情况 1: 没有任何配置
    if (profiles.isEmpty) {
      if (_selectedProfileId != null) {
        _selectedProfileId = null;
        _currentFields = [];
        _dynamicValues.clear();
        notifyListeners();
      }
      return;
    }

    // 情况 2: 当前有选中，但检查该 ID 是否还在新的列表里
    if (_selectedProfileId != null) {
      bool exists = profiles.any((p) => p.id == _selectedProfileId);
      if (exists) {
        // ID 依然有效，不做任何处理
        return;
      }
    }

    // 情况 3: _selectedProfileId 为 null，或者原本的 ID 在新列表里找不到了
    // 自动选中第一个
    selectProfile(profiles.first.id);
  }

  List<RunnerProfile> get availableProfiles => _settingsProvider.profiles;

  RunnerProfile? get selectedProfile {
    if (_selectedProfileId == null) return null;
    return _settingsProvider.profiles.cast<RunnerProfile?>().firstWhere(
      (p) => p!.id == _selectedProfileId,
      orElse: () => null,
    );
  }

  Map<String, dynamic> get currentConfig => _dynamicValues;

  List<RunnerField> get fields => _currentFields;

  /// 获取当前并发限制
  int get concurrencyLimit => _jobManager.concurrencyLimit;

  /// 设置并发限制
  void updateConcurrencyLimit(int limit) {
    if (limit > 0 && limit != _jobManager.concurrencyLimit) {
      _jobManager.updateConcurrencyLimit(limit);
      notifyListeners();
    }
  }

  // 切换 Profile
  Future<void> selectProfile(String id) async {
    _selectedProfileId = id;
    _dynamicValues.clear();
    _currentFields = [];
    _isLoadingFields = true;
    notifyListeners();

    final profile = selectedProfile;
    if (profile != null) {
      // 根据类型获取 Runner 实例
      final runner = _jobManager.getRunner(profile.type);

      // 1. 异步获取所有字段
      final allFields = await runner.getConfigurableFields(base: profile.base);

      // 2. 筛选出需要在 "Run Page" 显示的字段
      _currentFields = allFields.where((f) => f.scope == .run).toList();

      // 3. 初始化默认值
      for (final f in _currentFields) {
        _dynamicValues[f.key] = f.defaultValueNotNull;
      }
    }

    _isLoadingFields = false;
    notifyListeners();
  }

  // 更新表单值
  void updateField(String key, dynamic value) {
    _dynamicValues[key] = value;
    notifyListeners();
  }
}
