import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:charset/charset.dart';

/// Unicode 替换字符，用于标识解码错误
const String _replacementChar = '\uFFFD';

/// 尝试解码字节数组为文本
/// [bytes]: 要解码的字节数组
/// [backtrace]: 是否启用回溯处理（忽略末尾错误字符）
/// [encodings]: UTF-8 失败后要尝试的编码列表，默认为 [gbk, shiftJis]
/// 返回解码后的字符串，如果所有尝试都失败则返回 null
String? tryDecode(
  Uint8List bytes, {
  bool backtrace = false,
  List<Encoding> encodings = const [gbk, shiftJis],
}) {
  if (bytes.isEmpty) return "";

  // 尝试 UTF-8 解码
  final utf8Result = _tryDecodeUtf8(bytes, backtrace: backtrace);
  if (utf8Result != null) return utf8Result;

  // 依次尝试指定的编码
  for (final encoding in encodings) {
    final result = _tryDecodeWithEncoding(
      bytes,
      encoding,
      backtrace: backtrace,
    );
    if (result != null) return result;
  }

  return null;
}

/// 读取文件开头并解码为文本
///
/// [filePath]: 文件路径
/// [maxBytes]: 读取的最大字节数，默认 4KB
/// [backtrace]: 是否启用回溯处理
/// [encodings]: UTF-8 失败后要尝试的编码列表
Future<String?> readTextFileHead(
  String filePath, {
  int maxBytes = 4096,
  bool backtrace = false,
  List<Encoding> encodings = const [gbk, shiftJis],
}) async {
  final file = File(filePath);
  if (!await file.exists()) return null;

  final bytes = await _readFileBytes(file, maxBytes);
  if (bytes == null || bytes.isEmpty) return "";

  return tryDecode(bytes, backtrace: backtrace, encodings: encodings);
}

// ============================================================
// 文件操作
// ============================================================

/// 读取文件的前 N 个字节
Future<Uint8List?> _readFileBytes(File file, int maxBytes) async {
  RandomAccessFile? raf;
  try {
    raf = await file.open(mode: FileMode.read);
    return await raf.read(maxBytes);
  } catch (e) {
    print("文件读取失败: $e");
    return null;
  } finally {
    await raf?.close();
  }
}

/// 尝试使用 UTF-8 解码
/// 利用 Dart 原生的 allowMalformed 支持，自动处理非法字节
/// [backtrace]: 是否允许忽略末尾的替换字符
String? _tryDecodeUtf8(Uint8List bytes, {required bool backtrace}) {
  final decoded = const Utf8Decoder(allowMalformed: true).convert(bytes);

  if (!backtrace) {
    // 不启用回溯时，只要包含替换字符就认为失败
    return decoded.contains(_replacementChar) ? null : decoded;
  }

  // 启用回溯时，检查替换字符是否只在末尾
  return _cleanIfTrailingErrorsOnly(decoded);
}

/// 尝试使用指定编码解码
///
/// [backtrace]: 是否启用末尾回溯（截断末尾字节重试）
String? _tryDecodeWithEncoding(
  Uint8List bytes,
  Encoding encoding, {
  required bool backtrace,
}) {
  try {
    return encoding.decode(bytes);
  } catch (e) {
    // 只有启用回溯时才尝试截断末尾字节
    if (!backtrace) return null;
    return _decodeWithBacktrack(bytes, encoding);
  }
}

/// 回退解码：截断末尾字节后重试
///
/// 用于处理多字节编码（如 GBK、Shift-JIS）的末尾截断情况
String? _decodeWithBacktrack(Uint8List bytes, Encoding encoding) {
  const maxBacktrack = 2; // 多字节编码最多回退 2 字节

  for (int i = 1; i <= maxBacktrack && i < bytes.length; i++) {
    try {
      final truncated = bytes.sublist(0, bytes.length - i);
      return encoding.decode(truncated);
    } catch (_) {
      continue;
    }
  }
  return null;
}

// ============================================================
// 验证与清理
// ============================================================

/// 检查并清理解码结果
///
/// 如果替换字符（�）仅出现在末尾，说明是正常的截断，可以安全清理
/// 如果中间出现替换字符，说明编码不匹配，返回 null
String? _cleanIfTrailingErrorsOnly(String text) {
  if (!text.contains(_replacementChar)) return text;

  final firstErrorPos = text.indexOf(_replacementChar);
  final suffix = text.substring(firstErrorPos);

  // 检查是否所有错误字符都在末尾
  final isTrailingOnly = suffix.split('').every((c) => c == _replacementChar);

  return isTrailingOnly ? text.substring(0, firstErrorPos) : null;
}
