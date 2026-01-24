import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

Directory? appDoc;

mixin ConfigPersistenceMixin on ChangeNotifier {
  static final _encoder = JsonEncoder.withIndent('  ');
  // 需要子类实现的抽象方法
  String get configName;
  void loads(dynamic jsonData);
  dynamic dumps();
  void loadDefaultConfig(bool isError);

  // 异步获取默认保存路径
  Future<String> getDefaultSavePath() async {
    final directory = await getApplicationSupportDirectory();
    return '${directory.path}/$configName.json';
  }

  // 从文件加载配置
  Future<void> loadFromFile([String? filePath]) async {
    final path = filePath ?? await getDefaultSavePath();
    final isDefaultPath = filePath == null;
    try {
      final file = File(path);

      // 检查文件是否存在
      if (!await file.exists()) {
        if (isDefaultPath) {
          // 只有在使用默认路径且文件不存在时才静默加载默认配置
          loadDefaultConfig(false);
          notifyListeners();
          await saveToFile();
          return;
        } else {
          // 指定路径不存在时抛出异常
          throw FileSystemException('File not found', path);
        }
      }

      // 读取并解析文件
      final content = await file.readAsString();
      final jsonData = jsonDecode(content);

      // 加载配置
      loads(jsonData);
      notifyListeners();
    } catch (e) {
      if (isDefaultPath && e is FileSystemException) {
        // 默认路径且文件不存在的情况已在上面处理
        rethrow;
      } else if (isDefaultPath && (e is FormatException || e is TypeError)) {
        // 默认路径但配置损坏
        loadDefaultConfig(true);
        await saveToFile();
        notifyListeners();
      } else {
        // 其他所有错误情况都重新抛出
        rethrow;
      }
    }
  }

  // 保存配置到文件
  Future<void> saveToFile([String? filePath]) async {
    final path = filePath ?? await getDefaultSavePath();
    try {
      final file = File(path);

      // 确保目录存在
      await file.parent.create(recursive: true);

      // 生成并保存JSON数据
      final jsonData = dumps();
      final content = _encoder.convert(jsonData);
      await file.writeAsString(content);
    } catch (e) {
      rethrow;
    }
  }
}
