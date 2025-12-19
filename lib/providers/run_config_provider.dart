import 'package:flutter/material.dart';
import '../models/runner_config.dart';
import '../models/test_case.dart';
import 'dart:typed_data';

class RunConfigProvider extends ChangeNotifier {
  // 1. 源代码路径
  String sourcePath = "";

  // 2. 运行配置
  RunnerConfig? config;

  // 3. 测试用例列表 (输入/预期)
  List<TestCase> testCases = [];

  // --- Actions ---

  void updateSourcePath(String newPath) {
    sourcePath = newPath;
    notifyListeners();
  }

  void updateSourceCodeAndSaveTemp(String newCode) {
    //TODO: 保存到临时文件
    var newPath = "temp_file_path.dart";
    sourcePath = newPath;
    notifyListeners();
  }

  void addTestCase(
    Uint8List input,
    Uint8List expect, {
    String inputName = 'case.in',
    String expectName = 'case.out',
  }) {
    testCases.add(
      .new(
        input: input,
        expect: expect,
        inputName: inputName,
        expectName: expectName,
      ),
    );
    notifyListeners();
  }

  void clearTestCases() {
    testCases.clear();
    notifyListeners();
  }

  void updateConfig(RunnerConfig newConfig) {
    config = newConfig;
    notifyListeners();
  }

  // 校验是否可以运行
  bool get canRun => sourcePath.isNotEmpty && testCases.isNotEmpty;
}
