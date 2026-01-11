import 'package:uuid/uuid.dart';

/// 测试样例数据模型，持有名称和输入输出的路径和文件名
class TestCase {
  final String id;
  final String name; // 样例名，例如 "case1"

  String? inputPath;
  String? inputFileName; // 用于展示，例如 "case1.in"

  String? expectPath;
  String? expectFileName; // 用于展示，例如 "case1.out"

  TestCase({
    required this.name,
    String? id,
    this.inputPath,
    this.inputFileName,
    this.expectPath,
    this.expectFileName,
  }) : id = id ?? const Uuid().v4();

  // 判断是否完整配对
  bool get isReady => inputPath != null && expectPath != null;

  @override
  String toString() => 'TestCase(name: $name, ready: $isReady)';
}
