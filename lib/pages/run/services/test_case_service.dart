import 'dart:io';
import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:path/path.dart' as p;
import 'package:archive/archive_io.dart';
import 'package:uuid/uuid.dart';
import 'package:clear_judge/utils/cache_manager.dart';

enum TestCaseFileType { input, output, unknown }

class FileParseResult extends Equatable {
  final String name;
  final TestCaseFileType type;

  const FileParseResult(this.name, this.type);

  @override
  List<Object?> get props => [name, type];
}

class TestCaseService {
  static const _uuid = Uuid();

  /// 核心逻辑：根据文件名解析 样例名 和 文件类型
  /// 规则：
  /// - *.in -> Input
  /// - *.out, *.ans -> Output
  /// - 名字为 去掉后缀的部分
  static FileParseResult parseFileName(String filePath) {
    final fileName = p.basename(filePath);
    final ext = p.extension(filePath).toLowerCase();
    final nameWithoutExt = p.basenameWithoutExtension(filePath);

    if (ext == '.in') {
      return FileParseResult(nameWithoutExt, TestCaseFileType.input);
    } else if (ext == '.out' || ext == '.ans') {
      return FileParseResult(nameWithoutExt, TestCaseFileType.output);
    } else {
      return FileParseResult(fileName, TestCaseFileType.unknown);
    }
  }

  /// 判断是否是系统隐藏文件或无用文件
  static bool isHiddenOrSystemFile(String filePath) {
    final name = p.basename(filePath);
    return name.startsWith('.') || // .DS_Store, .git
        name.startsWith('__MACOSX'); // macOS zip metadata
  }

  /// 解压 ZIP 并扁平化所有文件到临时目录
  /// 返回所有解压出来的文件的绝对路径列表
  static Future<List<String>> extractAndFlattenZip(String zipPath) async {
    try {
      final bytes = await File(zipPath).readAsBytes();
      return await extractAndFlattenZipFromBytes(bytes);
    } catch (e) {
      print('Error reading zip file: $e');
      throw Exception("Failed to read zip file: $e");
    }
  }

  /// 从 Uint8List 字节数组解压 ZIP 并扁平化所有文件到临时目录
  /// 返回所有解压出来的文件的绝对路径列表
  static Future<List<String>> extractAndFlattenZipFromBytes(
    Uint8List bytes,
  ) async {
    final extractedFiles = <String>[];

    try {
      // 1. 解码 Zip
      final archive = ZipDecoder().decodeBytes(bytes);

      // 2. 准备临时目录
      final cacheDir = CacheManager.cacheDir;
      final sessionDir = Directory(
        p.join(cacheDir.path, 'unzip', 'judge_cases_${_uuid.v4()}'),
      );
      await sessionDir.create(recursive: true);

      // 3. 遍历解压
      for (final file in archive) {
        if (!file.isFile) continue;
        if (isHiddenOrSystemFile(file.name)) continue;

        // 获取文件名（忽略 Zip 里的文件夹结构，实现扁平化）
        final filename = p.basename(file.name);

        // 写入文件
        final outPath = p.join(sessionDir.path, filename);
        final outFile = File(outPath);
        await outFile.create(recursive: true);
        await outFile.writeAsBytes(file.content as List<int>);

        extractedFiles.add(outPath);
      }
    } catch (e) {
      print('Error unzipping bytes: $e');
      throw Exception("Failed to unzip from bytes: $e");
    }

    return extractedFiles;
  }

  /// 遍历目录
  /// [rootPath] 起始目录
  /// [maxDepth] 最大遍历深度，-1 表示无限深，0 表示只看当前目录的文件
  static Stream<String> walkDirectory(
    String rootPath, {
    int maxDepth = 2,
  }) async* {
    final dir = Directory(rootPath);

    // 使用 try-catch 捕获权限错误 (FileSystemException)
    try {
      // 这里的 recursive设为false，我们自己手动控制递归以实现 maxDepth
      await for (final entity in dir.list(
        recursive: false,
        followLinks: false,
      )) {
        if (isHiddenOrSystemFile(entity.path)) continue;

        if (entity is File) {
          yield entity.path;
        } else if (entity is Directory) {
          // 递归调用
          if (maxDepth == -1) {
            // 无限深度
            yield* walkDirectory(entity.path, maxDepth: -1);
          } else if (maxDepth > 0) {
            // 有限深度，减 1 继续递归
            yield* walkDirectory(entity.path, maxDepth: maxDepth - 1);
          }
        }
      }
    } catch (e) {
      // 遇到没有权限读取的目录，直接跳过，不中断整个流程
      print("Access denied or error reading dir: $rootPath, error: $e");
    }
  }

  /// 处理文件路径列表，返回所有单文件路径的流（已解压、已扁平化）
  /// 自动处理：
  /// - 目录：递归遍历（最大深度2）
  /// - ZIP文件：解压并返回其中的文件
  /// - 普通文件：直接返回
  /// - 跳过隐藏/系统文件
  static Stream<String> processFilePaths(List<String> paths) async* {
    for (final path in paths) {
      if (isHiddenOrSystemFile(path)) continue;

      FileSystemEntityType type;
      try {
        type = await FileSystemEntity.type(path);
      } catch (e) {
        // 无法访问的路径，跳过
        continue;
      }

      // 1. 处理目录：递归遍历
      if (type == FileSystemEntityType.directory) {
        yield* walkDirectory(path, maxDepth: 2);
      }
      // 2. 处理文件
      else if (type == FileSystemEntityType.file) {
        final ext = p.extension(path).toLowerCase();

        // 2.1 ZIP文件：解压后递归处理
        if (ext == '.zip') {
          try {
            final extractedPaths = await extractAndFlattenZip(path);
            yield* processFilePaths(extractedPaths);
          } catch (e) {
            // 解压失败，跳过
            print('Failed to process zip file: $path, error: $e');
          }
        }
        // 2.2 普通文件：直接返回
        else {
          yield path;
        }
      }
    }
  }
}
