import 'package:cross_file/cross_file.dart';
import 'dart:typed_data';

import 'file_impl/file_manager_stub.dart'
    if (dart.library.io) 'file_impl/file_manager_io.dart'
    if (dart.library.html) 'file_impl/file_manager_web.dart';

class FileManager {
  static final FileManager _instance = FileManager._internal();
  factory FileManager() => _instance;
  FileManager._internal();

  final _platform = getFileManager();

  Future<String> registerFile(XFile file) => _platform.registerAndLock(file);

  Future<Uint8List> readBytes(String path) => _platform.readBytes(path);

  Future<String> readString(String path) => _platform.readString(path);

  Future<void> releaseFile(String path) => _platform.revokeOrUnlock(path);
}
