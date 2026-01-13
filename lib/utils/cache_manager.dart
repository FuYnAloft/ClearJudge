import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class CacheManager {
  static late final Directory cacheDir;
  static late final Directory tempDir;
  static late final String cachePath;
  static late final String tempPath;

  static Future<void> init() async {
    cacheDir = await getApplicationCacheDirectory();
    cachePath = cacheDir.path;
    final systemTempDir = await getTemporaryDirectory();
    tempPath = p.join(systemTempDir.path, 'clear_judge_temp');
    tempDir = Directory(tempPath);
    if (!await tempDir.exists()) {
      await tempDir.create(recursive: true);
    }
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
  }

  // TODO: 实现清理逻辑
  static Future<void> clearAll() async => throw UnimplementedError();
}
