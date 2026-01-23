import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:clear_judge/models/bank_defs.dart';

class BankService {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  /// 内存缓存：Key 是标准化的 baseUrl, Value 是题目列表
  static final Map<String, List<RemoteProblem>> _indexCache = {};

  /// 获取题目索引
  /// [forceRefresh] 为 true 时强制发起网络请求并更新缓存
  static Future<List<RemoteProblem>> fetchIndex(
    String baseUrl, {
    bool forceRefresh = false,
  }) async {
    // 1. 标准化 URL (去掉末尾斜杠以作为 Key)
    final normalizedKey = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;

    // 2. 如果不强制刷新且缓存存在，直接返回缓存
    if (!forceRefresh && _indexCache.containsKey(normalizedKey)) {
      return _indexCache[normalizedKey]!;
    }

    // 3. 构建请求 URL
    final requestUrl = '$normalizedKey/index';

    try {
      final response = await _dio.get(requestUrl);
      final data = response.data as Map<String, dynamic>;

      final problems = data.entries
          .map(
            (e) =>
                RemoteProblem.fromJson(e.key, e.value as Map<String, dynamic>),
          )
          .toList();

      // 4. 更新缓存
      _indexCache[normalizedKey] = problems;
      return problems;
    } catch (e) {
      throw Exception('Failed to fetch index from $baseUrl: $e');
    }
  }

  /// 下载题目压缩包 (通常不缓存，因为文件可能很大且变动不频繁，依赖浏览器/Dio层级缓存即可，或者按需下载)
  static Future<Uint8List> downloadCases(
    String baseUrl,
    String problemId,
  ) async {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final url = '$normalizedBase/cases/$problemId';

    try {
      final response = await _dio.get(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data);
    } catch (e) {
      throw Exception('Failed to download cases for $problemId: $e');
    }
  }

  /// 清除指定或所有缓存
  static void clearCache([String? baseUrl]) {
    if (baseUrl != null) {
      final normalizedKey = baseUrl.endsWith('/')
          ? baseUrl.substring(0, baseUrl.length - 1)
          : baseUrl;
      _indexCache.remove(normalizedKey);
    } else {
      _indexCache.clear();
    }
  }
}
