import 'dart:collection';

import 'package:clear_judge/mixins/config_persistence_mixin.dart';
import 'package:clear_judge/models/bank_defs.dart';
import 'package:clear_judge/pages/run/providers/test_cases_provider.dart';
import 'package:clear_judge/services/bank_service.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class BankConfigProvider extends ChangeNotifier with ConfigPersistenceMixin {
  List<BankConfig> _configs = [];

  List<BankConfig> get configs => UnmodifiableListView(_configs);

  BankConfigProvider();

  // 实现 ConfigPersistenceMixin 的抽象方法
  @override
  String get configName => 'bank_config';

  @override
  void loads(dynamic jsonData) {
    if (jsonData is! Map<String, dynamic>) {
      throw FormatException('Invalid JSON format for bank config');
    }

    final configsList = jsonData['configs'] as List<dynamic>?;
    if (configsList == null) {
      throw FormatException('Missing configs field');
    }

    _configs = configsList
        .map((item) => BankConfig.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  dynamic dumps() {
    return {'configs': _configs.map((config) => config.toJson()).toList()};
  }

  @override
  void loadDefaultConfig(bool isError) {
    _configs = [
      BankConfig(
        id: const Uuid().v4(),
        name: 'Public Bank (Demo)',
        url: 'http://10.129.241.144:1234',
      ),
      BankConfig(
        id: const Uuid().v4(),
        name: 'Local Server (Dev)',
        url: 'http://127.0.0.1:8000',
      ),
    ];
  }

  // 添加配置
  void addConfig(String name, String url) {
    _configs.add(BankConfig.create(name: name, url: url));
    notifyListeners();
  }

  // 更新配置
  void updateConfig(String id, String name, String url) {
    final index = _configs.indexWhere((c) => c.id == id);
    if (index != -1) {
      _configs[index] = _configs[index].copyWith(name: name, url: url);
      notifyListeners();
    }
  }

  // 删除配置
  void removeConfig(String id) {
    _configs.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  /// 核心业务逻辑：从指定题库拉取题目并注入到 TestCasesProvider
  Future<void> fetchAndImportCases({
    required BankConfig config,
    required String problemId,
    required TestCasesProvider casesProvider,
  }) async {
    try {
      // 1. 下载 Bytes
      final zipBytes = await BankService.downloadCases(config.url, problemId);

      // 2. 注入到 TestCasesProvider (利用已有的 addZipBytes)
      await casesProvider.addZipBytes(zipBytes);
    } catch (e) {
      rethrow; // 抛出异常给 UI 层处理
    }
  }
}
