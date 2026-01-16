import 'dart:async';
import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/models/runner_defs.dart';

/// 封装运行请求的参数
class RunRequest {
  /// 源代码内容或路径
  final String source;

  /// 输入文件路径
  final String inputPath;

  /// 可执行 或 URL
  final String base;

  /// 合并后的所有配置 (Static + Dynamic)
  final Map<String, dynamic> config;

  /// 唯一的批次 ID，用于标识一整次运行
  final String batchId;

  RunRequest({
    required this.source,
    required this.inputPath,
    required this.base,
    required this.config,
    required this.batchId,
  });
}

/// 执行器接口
abstract class CodeRunner {
  /// 检查指定的运行环境是否可用
  Future<bool> checkBaseAvailable(String base);

  /// 获取可配置字段列表
  Future<List<RunnerField>> getConfigurableFields({String? base});

  /// 运行代码
  Stream<RunResult> run(RunRequest request);

  /// 取消所有正在运行的任务
  Future<void> cancelAll();
}
