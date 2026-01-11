import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:path/path.dart' as p;
import 'package:archive/archive_io.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';

enum TestCaseFileType { input, output, unknown }

class FileParseResult extends Equatable {
  final String name;
  final TestCaseFileType type;

  FileParseResult(this.name, this.type);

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
    final extractedFiles = <String>[];

    try {
      // 1. 读取 Zip
      final bytes = await File(zipPath).readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      // 2. 准备临时目录
      final tempDir = await getTemporaryDirectory();
      final sessionDir = Directory(
        p.join(tempDir.path, 'clear_judge', 'judge_cases_${_uuid.v4()}'),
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
      print('Error unzipping file: $e');
      // 如果解压失败，可以抛出异常让 Provider 处理，或者返回空列表
      throw Exception("Failed to unzip: $e");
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
}
