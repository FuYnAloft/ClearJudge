import 'dart:math';
import 'dart:typed_data';
import 'package:clear_judge/models/judge_result.dart';
import 'package:clear_judge/models/judge_status.dart';
import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/models/run_status.dart';

class JudgerService {
  final Random _rng = Random();

  // TODO: 实现判题逻辑
  /// 核心评测方法
  /// [runResult] 运行结果，包含 stdout
  /// [expectPath] 预期输出文件的路径
  Future<JudgeResult> judge(RunResult runResult, String expectPath) async {
    // 1. 如果运行本身就非 Success (如 TLE, RE, SystemError)，直接透传状态
    if (runResult.stat != RunStatus.success) {
      return JudgeResult(
        status: _mapRunStatusToJudgeStatus(runResult.stat, runResult.exitCode),
        message: _extractErrorMessage(runResult),
      );
    }

    // 2. 模拟读取预期输出文件 (在真实逻辑中，这里读取 expectPath 的内容)
    // File(expectPath).readAsBytes();

    // 3. 模拟比对耗时
    await Future.delayed(const Duration(milliseconds: 50));

    // 4. 随机返回 AC 或 WA (Mock 逻辑)
    // 80% 概率 AC
    final isAc = _rng.nextInt(10) < 8;

    if (isAc) {
      return JudgeResult.ac();
    } else {
      return JudgeResult.wa(msg: "Read '10', expected '20' at line 1.");
    }
  }

  JudgeStatus _mapRunStatusToJudgeStatus(RunStatus runStat, int exitCode) {
    return switch (runStat) {
      .timeout => .timeLimitExceeded,
      .failed => .runtimeError,
      .canceled => .canceled,
      .connectionError ||
      .internalError ||
      .remoteError ||
      .error => .internalError,
      _ => .unknown,
    };
  }

  String? _extractErrorMessage(RunResult res) {
    if (res.stderr.isNotEmpty) {
      // 简单转换 stderr 为 string，真实场景可能需要处理编码
      // TODO: 处理可能的二进制输出
      try {
        return String.fromCharCodes(res.stderr);
      } catch (_) {
        return "Binary stderr output";
      }
    }
    return null;
  }
}
