import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clear_judge/models/bank_defs.dart';
import 'package:clear_judge/services/bank_service.dart';
import 'package:clear_judge/pages/run/providers/test_cases_provider.dart';

class BankConfigProvider extends ChangeNotifier {
  List<BankConfig> _configs = [];

  List<BankConfig> get configs => UnmodifiableListView(_configs);

  BankConfigProvider();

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

  // 模拟从文件加载 (包含本地测试用的默认配置)
  Future<void> loadFromFile() async {
    // TODO: 实现真正的本地存储读取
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
    notifyListeners();
  }

  Future<void> saveToFile() async {
    // TODO: 实现保存逻辑
    throw UnimplementedError();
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
