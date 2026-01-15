import 'dart:io';
import 'dart:math';
import 'package:clear_judge/models/diff/diff_result.dart';
import 'package:clear_judge/models/judge_result.dart';
import 'package:clear_judge/models/judge_status.dart';
import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/models/run_status.dart';
import 'package:clear_judge/utils/text_file_utils.dart';

class JudgerService {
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

    // 2. 读取预期和实际输出
    final expectedBytes = await File(expectPath).readAsBytes();
    final actualBytes = runResult.stdout;

    // 3. 解码
    String? expectedOutput = tryDecode(expectedBytes);
    String? actualOutput = tryDecode(actualBytes);

    if (expectedOutput == null || actualOutput == null) {
      if (expectedBytes == actualBytes) {
        return JudgeResult(
          status: .accepted,
          diff: .reject(.binary(rejectButSame: true)),
        );
      } else {
        return JudgeResult(status: .wrongAnswer, diff: .reject(.binary()));
      }
    }

    final diffResult = DiffResult(
      expectedOutput,
      actualOutput,
      maxLines: 10000,
    );
    if (diffResult.isSame) {
      return JudgeResult(status: .accepted, diff: diffResult);
    } else {
      return JudgeResult(status: .wrongAnswer, diff: diffResult);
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
