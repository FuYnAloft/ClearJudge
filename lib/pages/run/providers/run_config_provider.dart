import 'package:clear_judge/services/job_manager.dart';
import 'package:flutter/material.dart';
import 'package:clear_judge/models/runner_defs.dart';
import '../../../providers/global_settings_provider.dart';

class RunConfigProvider extends ChangeNotifier {
  final GlobalSettingsProvider _settingsProvider;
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
