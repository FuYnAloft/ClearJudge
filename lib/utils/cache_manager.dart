import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'log.dart';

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
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    if (!await tempDir.exists()) {
      await tempDir.create(recursive: true);
    }
  }

  static Future<void> clearAll() async {
    try {
      Log.i('Starting to clear cache and temp directories.');
      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true);
      }
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
      await cacheDir.create(recursive: true);
      await tempDir.create(recursive: true);
    } catch (e) {
      // 处理错误
      Log.e('Error clearing cache: $e');
      return;
    }
    Log.i('Cache and temp directories cleared successfully.');
  }
}
