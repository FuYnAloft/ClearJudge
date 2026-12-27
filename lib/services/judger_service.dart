import 'dart:io';
import 'package:clear_judge/models/diff/diff_result.dart';
import 'package:clear_judge/models/judge_result.dart';
import 'package:clear_judge/models/judge_status.dart';
import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/models/run_status.dart';
import 'package:clear_judge/utils/text_file_utils.dart';
import 'package:collection/collection.dart';

class JudgerService {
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
    String? expectedOutput = tryDecode(expectedBytes, encodings: const []);
    String? actualOutput = tryDecode(actualBytes, encodings: const []);

    if (expectedOutput == null || actualOutput == null) {
      // Uint8List 的 == 比较的是引用，这里要逐字节比较内容
      if (const ListEquality<int>().equals(expectedBytes, actualBytes)) {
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
      final err = tryDecode(res.stderr);
      if (err != null) {
        return err;
      } else {
        return "Binary stderr output";
      }
    }
    return null;
  }
}
