import 'package:uuid/uuid.dart';

/// 题库服务器配置
class BankConfig {
  final String id;
  String name;
  String url;

  BankConfig({required this.id, required this.name, required this.url});

  // 方便创建一个空的默认配置
  factory BankConfig.create({String name = 'New Bank', String url = ''}) {
    return BankConfig(id: const Uuid().v4(), name: name, url: url);
  }
}

/// 远程题目信息
class RemoteProblem {
  final String id;
  final String title;
  final bool hasCases;

  RemoteProblem({
    required this.id,
    required this.title,
    required this.hasCases,
  });

  factory RemoteProblem.fromJson(String id, Map<String, dynamic> json) {
    return RemoteProblem(
      id: id,
      title: json['title'] as String? ?? 'Unknown',
      hasCases: json['has_cases'] as bool? ?? false,
    );
  }

  // 用于DropdownSearch显示的文本
  @override
  String toString() => '$id. $title';

  // 用于搜索比对
  bool userFilter(String filter) {
    return id.toLowerCase().contains(filter.toLowerCase()) ||
        title.toLowerCase().contains(filter.toLowerCase());
  }
}
