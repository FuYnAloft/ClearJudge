import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:charset/charset.dart';

const String _fffd = '\uFFFD'; // 替换字符

String? tryDecodeWithSmartFallback(Uint8List bytes) {
  if (bytes.isEmpty) return "";

  // 1. 尝试 UTF-8 (原生支持替换模式)
  final utf8Result = _decodeUtf8(bytes);
  if (utf8Result != null) return utf8Result;

  // 2. 尝试 GBK
  final gbkResult = _decodeWithBacktrack(bytes, gbk);
  if (gbkResult != null) return gbkResult;

  // 3. 尝试 Shift-JIS
  final sjisResult = _decodeWithBacktrack(bytes, shiftJis);
  if (sjisResult != null) return sjisResult;

  return null;
}

/// UTF-8 特化处理：利用 allowMalformed 产生 FFFD 并检测位置
String? _decodeUtf8(Uint8List bytes) {
  // allowMalformed: true 会在非法字节处放入
  String decoded = const Utf8Decoder(allowMalformed: true).convert(bytes);
  return _verifyAndClean(decoded);
}

/// 通用回退处理：模拟 FFFD 逻辑
/// 因为大部分第三方库遇到错误直接 throw，我们通过截断末尾并重试来判断是否是“末尾截断”
String? _decodeWithBacktrack(Uint8List bytes, Encoding encoding) {
  try {
    // 尝试完整解码
    return encoding.decode(bytes);
  } catch (e) {
    // 如果完整解码失败，尝试回退 1-2 字节（GBK/SJIS 主要为双字节编码）
    for (int i = 1; i <= 2 && i < bytes.length; i++) {
      try {
        final truncatedBytes = bytes.sublist(0, bytes.length - i);
        return encoding.decode(truncatedBytes);
      } catch (_) {
        continue;
      }
    }
  }
  return null;
}

/// 核心逻辑：检测 FFFD 是否只出现在末尾
String? _verifyAndClean(String input) {
  if (!input.contains(_fffd)) return input;

  // 找到第一个  的位置
  int firstFFFD = input.indexOf(_fffd);

  // 检查从第一个  开始往后，是否全都是
  // 并且这些  是否都在字符串的末尾（通常截断只会产生1-3个 ）
  String suffix = input.substring(firstFFFD);
  bool allTrailing = suffix.split('').every((char) => char == _fffd);

  if (allTrailing) {
    // 如果全在末尾，说明是截断，返回截断前的部分
    return input.substring(0, firstFFFD);
  } else {
    // 如果中间出现了 ，说明编码根本不对
    return null;
  }
}

/// 尝试读取文件开头并解码
/// [filePath]: 文件路径
/// [maxBytes]: 读取的最大字节数，默认为 4KB (足够判断编码)
Future<String?> readTextFileHead(String filePath, {int maxBytes = 4096}) async {
  final file = File(filePath);
  if (!await file.exists()) return null;

  Uint8List bytes;
  RandomAccessFile? raf;

  try {
    // 1. 以随机访问模式打开文件，只读取开头部分
    raf = await file.open(mode: FileMode.read);
    bytes = await raf.read(maxBytes);
  } catch (e) {
    print("文件读取失败: $e");
    return null;
  } finally {
    await raf?.close();
  }

  if (bytes.isEmpty) return "";

  // 2. 依次尝试解码
  return tryDecodeWithSmartFallback(bytes);
}
