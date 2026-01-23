import 'dart:io';
import 'package:clear_judge/utils/guard_async.dart';
import 'package:collection/collection.dart' show compareNatural;
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:clear_judge/models/test_case.dart';
import 'package:clear_judge/pages/run/services/test_case_service.dart';

class TestCasesProvider extends ChangeNotifier {
  /// 主数据源：Key 是样例名称 (case1)，Value 是 TestCase 对象
  final Map<String, TestCase> _caseMap = {};

  /// 无法识别的文件列表
  final List<String> _unknownFiles = [];

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // --- Getters ---

  /// 获取所有已完全配对的样例 (Ready)
  /// 支持按自然顺序排序
  List<TestCase> get pairedCases {
    final list = _caseMap.values.where((tc) => tc.isReady).toList();
    list.sort((a, b) => compareNatural(a.name, b.name));
    return list;
  }

  /// 获取只有一半的孤儿样例 (Orphan)
  List<TestCase> get orphanCases {
    final list = _caseMap.values.where((tc) => !tc.isReady).toList();
    list.sort((a, b) => compareNatural(a.name, b.name));
    return list;
  }

  /// 获取未知文件路径
  List<String> get unknownFiles => List.unmodifiable(_unknownFiles);

  /// 所有的 Map (调试或全量展示用)
  Map<String, TestCase> get rawMap => _caseMap;

  // --- Actions ---

  /// 通用入口：添加一组文件路径
  /// 会自动判断是普通文件还是压缩包，并递归处理目录
  Future<void> addFiles(List<String> paths) async {
    _isLoading = true;
    notifyListeners();

    try {
      // 使用 service 层的 processFilePaths 获取所有单文件路径
      await for (final filePath in TestCaseService.processFilePaths(paths)) {
        _processSingleFile(filePath);
      }

      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 处理单个文件路径
  void _processSingleFile(String path) {
    final result = TestCaseService.parseFileName(path);

    if (result.type == TestCaseFileType.unknown) {
      _unknownFiles.add(path);
      return;
    }

    // 查找或新建 TestCase
    final name = result.name;
    final testCase = _caseMap.putIfAbsent(name, () => TestCase(name: name));

    // 根据类型更新字段
    if (result.type == TestCaseFileType.input) {
      testCase.inputPath = path;
      testCase.inputFileName = p.basename(path);
    } else {
      testCase.expectPath = path;
      testCase.expectFileName = p.basename(path);
    }
  }

  /// UI 交互：打开文件选择器
  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      lockParentWindow: true,
      allowMultiple: true,
      type: FileType.custom,
      // 允许 zip 和常见文本格式
      allowedExtensions: ['in', 'out', 'ans', 'txt', 'zip'],
    );

    if (result != null) {
      // 过滤掉可能为 null 的 path (Web端是 null，但我们现在是 Desktop)
      final paths = result.paths.whereType<String>().toList();
      await addFiles(paths);
    }
  }

  late final VoidCallback pickFiles = guardAsync(_pickFiles);

  /// 删除某个样例
  void deleteCase(String name) {
    _caseMap.remove(name);
    notifyListeners();
  }

  /// 清除所有
  void clear() {
    _caseMap.clear();
    _unknownFiles.clear();
    notifyListeners();
  }

  /// 添加 Uint8List 格式的压缩包
  /// 会自动解压并处理其中的测试用例文件
  Future<void> addZipBytes(Uint8List zipBytes) async {
    _isLoading = true;
    notifyListeners();

    try {
      // 解压压缩包
      final extractedPaths =
          await TestCaseService.extractAndFlattenZipFromBytes(zipBytes);

      // 处理解压后的文件
      for (final filePath in extractedPaths) {
        _processSingleFile(filePath);
      }

      notifyListeners();
    } catch (e) {
      print('Failed to process zip bytes: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
