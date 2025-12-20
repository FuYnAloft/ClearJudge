import 'dart:async';
import 'dart:typed_data';
import 'dart:js_interop'; // 【新】用于 Dart 与 JS 类型互转
import 'package:web/web.dart' as web; // 【新】替换 dart:html
import 'package:cross_file/cross_file.dart';

import 'file_manager_stub.dart';

class FileManagerWeb extends FileManagerPlatform {
  @override
  Future<String> registerAndLock(XFile file) async {
    // 1. 检查 path 是否已经是可用的 Blob URL
    // cross_file 的某些版本在 Web 上可能已经为你生成了 Blob URL
    if (file.path.startsWith('blob:')) {
      return file.path;
    }

    // 2. 如果不是 (例如只是个文件名 "image.png")，我们需要手动生成 Blob URL
    // 注意：这里必须读取文件内容 (Bytes) 才能创建新的 Blob
    // 这是一个"保底"方案，确保绝对不会 404
    final bytes = await file.readAsBytes();

    // 【新写法】使用 package:web 创建 Blob
    // 步骤: Uint8List -> JSUint8Array -> JSArray -> Blob
    final jsData = bytes.toJS;
    final blobParts = [jsData].toJS; // 将 Dart List 转为 JS Array

    // 创建 Blob 对象
    final blob = web.Blob(blobParts);

    // 生成 URL (相当于当年的 html.Url.createObjectURL)
    final blobUrl = web.URL.createObjectURL(blob);

    print("Web (package:web): 生成并锁定 Blob URL -> $blobUrl");
    return blobUrl;
  }

  @override
  Future<Uint8List> readBytes(String path) async {
    // XFile 底层支持直接读取 blob: 路径
    return XFile(path).readAsBytes();
  }

  @override
  Future<String> readString(String path) async {
    return XFile(path).readAsString();
  }

  @override
  Future<void> revokeOrUnlock(String path) async {
    if (path.startsWith('blob:')) {
      // 【新写法】销毁 Blob URL
      web.URL.revokeObjectURL(path);
      print("Web (package:web): Blob URL 已释放 -> $path");
    }
  }
}

FileManagerPlatform getFileManager() => FileManagerWeb();
