import 'dart:io';
import 'package:clear_judge/utils/guard_async.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:path/path.dart' as p;
import 'package:clear_judge/utils/cache_manager.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert' show utf8;

class SourceProvider extends ChangeNotifier {
  String? _filePath;
  String fileName = "No file selected";
  Uint8List? fileContent;
  bool isTemp = false; // 是否为临时文件
  String headContent = ""; // 文件开头内容预览

  String language = "unknown"; // 代码语言，可以根据文件扩展名设置，暂未实现

  bool get hasFile => _filePath != null;

  bool get hasContent => _filePath != null || fileContent != null;

  (String baseName, String extension) get fileNameParts {
    final ext = p.extension(fileName);
    final base = p.basenameWithoutExtension(fileName);
    return (base, ext);
  }

  Future<String?> getFilePath([bool saveTemp = true]) async {
    if (saveTemp && _filePath == null && fileContent != null) {
      await saveToTempFile(); // 保存到临时文件
    }
    return _filePath;
  }

  void setFilePath(String path) {
    _filePath = path;
    fileName = p.basename(path);
    fileContent = null; // 清除缓存内容
    isTemp = false;
    notifyListeners();
  }

  /// 选择本地文件，使用file_picker插件
  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      lockParentWindow: true,
      type: .any,
      // allowedExtensions: ['cpp', 'c', 'py', 'java', 'txt'], // 可选：限制文件类型
    );

    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      setFilePath(path);
    }
  }

  late final VoidCallback pickFile = guardAsync(_pickFile);

  /// 支持直接传入内容（比如粘贴代码）
  void setRawCode(String code, {String? name, String? ext}) {
    _filePath = null;
    fileName = _buildFileName(name, ext);
    fileContent = Uint8List.fromList(utf8.encode(code));
    isTemp = true;

    notifyListeners();
  }

  /// 将内容保存到临时文件
  Future<void> saveToTempFile() async {
    if (!isTemp || fileContent == null) return;

    final cacheDir = CacheManager.cacheDir;
    final cacheFilePath = p.join(cacheDir.path, fileName);
    final cacheFile = File(cacheFilePath);
    await cacheFile.writeAsBytes(fileContent!);
    _filePath = cacheFilePath;
    notifyListeners();
  }

  /// 重命名文件，如果是本地文件会复制一份到临时目录
  Future<void> renameFile({String? name, String? ext}) async {
    fileName = _buildFileName(name, ext);
    if (!isTemp && _filePath != null) {
      fileContent = await File(_filePath!).readAsBytes();
      isTemp = true;
    }
    _filePath = null;
    notifyListeners();
  }

  void clear() {
    _filePath = null;
    fileName = "No file selected";
    fileContent = null;
    isTemp = false;
    notifyListeners();
  }

  /// 获取文件的开头
  void getHead({int maxLines = 20, int maxBytes = 500}) {
    // TODO: 实现获取文件开头的逻辑
    headContent = "Mock head content preview...";
    notifyListeners();
  }

  String _buildFileName(String? name, String? ext) {
    String base = (name == null || name.isEmpty)
        ? 'paste_${DateFormat('yyyyMMdd_HHmmss_SSS').format(DateTime.now())}'
        : name;
    if (ext == null || ext.isEmpty) return base;

    // 如果 ext 不是以点开头，自动加上点
    String extension = ext.startsWith('.') ? ext : '.$ext';

    // 如果 base 已经以该扩展名结尾，就不加了
    if (base.toLowerCase().endsWith(extension.toLowerCase())) return base;

    return '$base$extension';
  }
}
