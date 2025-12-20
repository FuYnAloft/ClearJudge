import 'package:cross_file/cross_file.dart';
import 'dart:typed_data';

class FileManagerPlatform {
  Future<String> registerAndLock(XFile file) async =>
      throw UnimplementedError();
  Future<Uint8List> readBytes(String path) async => throw UnimplementedError();
  Future<String> readString(String path) async => throw UnimplementedError();
  Future<void> revokeOrUnlock(String path) async => throw UnimplementedError();
}

FileManagerPlatform getFileManager() =>
    throw UnsupportedError('Cannot create file manager');
