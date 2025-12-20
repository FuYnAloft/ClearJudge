import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:cross_file/cross_file.dart';

// 【修改点】：直接引用同级目录下的 stub 文件
import 'file_manager_stub.dart';

class FileManagerIO extends FileManagerPlatform {
  static final Map<String, RandomAccessFile> _lockedHandles = {};

  @override
  Future<String> registerAndLock(XFile file) async {
    final path = file.path;
    if (_lockedHandles.containsKey(path)) return path;

    try {
      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        final f = File(path);
        final raf = await f.open(mode: FileMode.read);
        await raf.lock(FileLock.exclusive);
        _lockedHandles[path] = raf;
        // print("Desktop: Locked $path");
      }
    } catch (e) {
      // print("Lock failed: $e");
    }
    return path;
  }

  @override
  Future<Uint8List> readBytes(String path) async {
    final raf = _lockedHandles[path];
    if (raf != null) {
      final length = await raf.length();
      await raf.setPosition(0);
      return await raf.read(length);
    }
    return File(path).readAsBytes();
  }

  @override
  Future<String> readString(String path) async {
    final bytes = await readBytes(path);
    return utf8.decode(bytes);
  }

  @override
  Future<void> revokeOrUnlock(String path) async {
    final raf = _lockedHandles[path];
    if (raf != null) {
      try {
        await raf.unlock();
        await raf.close();
        _lockedHandles.remove(path);
      } catch (e) {
        // print("Unlock failed: $e");
      }
    }
  }
}

FileManagerPlatform getFileManager() => FileManagerIO();
