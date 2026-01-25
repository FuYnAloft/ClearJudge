import 'dart:convert';
import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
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
      // 读取并解析文件
      final file = File(path);
      final content = await file.readAsString();
      final jsonData = jsonDecode(content);

      // 加载配置
      loads(jsonData);
      notifyListeners();
    } catch (e) {
      switch (e) {
        case FileSystemException():
          if (isDefaultPath) {
            // 使用默认路径且读取失败：静默加载默认配置
            loadDefaultConfig(false);
            notifyListeners();
            await saveToFile();
            return;
          } else {
            _showError(
              'Failed to read config file: $configName',
              '${e.osError}, path = $path',
            );
          }
        case FormatException():
          _showError(
            'Invalid config format: $configName',
            '${e.message}, path = $path',
          );
        default:
          _showError(
            'Unknown error on loading config: $configName',
            '$e, path = $path',
          );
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
      switch (e) {
        case FileSystemException():
          _showError(
            'Failed to write config file: $configName',
            '${e.osError}, path = $path',
          );
        default:
          _showError(
            'Unknown error on saving config: $configName',
            '$e, path = $path',
          );
      }
    }
  }

  static void _showError(String? title, String? subtitle) {
    BotToast.showSimpleNotification(
      title: title ?? 'Error',
      subTitle: subtitle,
      hideCloseButton: false,

      backgroundColor: Colors.red,
      titleStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      subTitleStyle: TextStyle(color: Colors.white),
      closeIcon: Icon(Icons.close, color: Colors.white),

      duration: Duration(seconds: 10),
    );
  }
}
