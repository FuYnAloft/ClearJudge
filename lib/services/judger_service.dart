import 'dart:math';
import 'package:clear_judge/models/judge_result.dart';
import 'package:clear_judge/models/judge_status.dart';
import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/models/run_status.dart';
import 'package:more/diff.dart';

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

class LineDiff {
  static const int ellipsisMagic = -1;

  final int? leftLineNumber;
  final int? rightLineNumber;
  final String left;
  final String right;
  final OperationType operationType;

  LineDiff({
    this.leftLineNumber,
    this.rightLineNumber,
    this.left = '',
    this.right = '',
    this.operationType = .equal,
  });

  LineDiff.ellipsis()
    : leftLineNumber = ellipsisMagic,
      rightLineNumber = ellipsisMagic,
      left = '...',
      right = '...',
      operationType = .equal;

  bool get hasleftMinus =>
      operationType == .delete || operationType == .replace;
  bool get hasRightPlus =>
      operationType == .insert || operationType == .replace;
  bool get isEllipsis =>
      leftLineNumber == ellipsisMagic && rightLineNumber == ellipsisMagic;

  @override
  String toString() {
    return 'LineDiff(leftLineNumber: $leftLineNumber, rightLineNumber: $rightLineNumber, left: "$left", right: "$right", operationType: $operationType)';
  }
}

enum DiffRejectReason { binary, tooLarge, other }

class DiffRejectMessage {
  final DiffRejectReason reason;
  final String message;
  final bool rejectButSame;

  DiffRejectMessage(
    this.reason, {
    this.message = '',
    this.rejectButSame = false,
  });
}

class DiffResult {
  final List<String> expectedLines;
  final List<String> actualLines;
  final DiffRejectMessage? rejectMessage;
  late final SequenceMatcher<String>? _matcher;

  DiffResult._internal(
    this.expectedLines,
    this.actualLines,
    this.rejectMessage,
  ) {
    if (rejectMessage == null) {
      _matcher = SequenceMatcher(source: expectedLines, target: actualLines);
    } else {
      _matcher = null;
    }
  }

  factory DiffResult(String expected, String actual, {int maxLines = -1}) {
    final expectedLines = expected
        .trimRight()
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trimRight())
        .toList();
    final actualLines = actual
        .trimRight()
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trimRight())
        .toList();

    // 检查是否超出最大行数
    if (maxLines > 0 &&
        (expectedLines.length > maxLines || actualLines.length > maxLines)) {
      final isSame = expectedLines == actualLines;
      return DiffResult.reject(
        DiffRejectMessage(
          .tooLarge,
          message: 'Content exceeds maximum lines ($maxLines)',
          rejectButSame: isSame,
        ),
      );
    }

    return DiffResult._internal(expectedLines, actualLines, null);
  }

  DiffResult.reject(DiffRejectMessage rejectMessage)
    : this._internal(const [], const [], rejectMessage);

  bool get isRejected => rejectMessage != null;

  List<LineDiff>? _fullDiffs;

  List<LineDiff>? _contextDiffs;

  int _contextLines = 3;

  int get contextLines => _contextLines;

  set contextLines(int lines) {
    if (lines != _contextLines) {
      _contextLines = lines;
      _contextDiffs = null; // Invalidate cached context diffs
    }
  }

  bool get isSame {
    if (isRejected) {
      return rejectMessage!.rejectButSame;
    }
    // Defensive check
    if (_matcher == null) {
      return true;
    }
    return expectedLines.length == actualLines.length &&
        _matcher.quickRatio == 1.0;
  }

  List<LineDiff> get fullDiffs => _fullDiffs ??= _getLineDiffs();

  List<LineDiff> get contextDiffs =>
      _contextDiffs ??= _getLineDiffs(contextLines);

  List<LineDiff> _getLineDiffs([int context = -1]) {
    if (_matcher == null || isRejected) {
      return [];
    }
    Iterable<Operation?> ops = context >= 0
        ? _matcher
              .groupedOperations(context: context)
              .expand((g) => [...g, null]) // null表示省略号
        : _matcher.operations;
    List<LineDiff> lineDiffs = ops.expand((op) sync* {
      if (op == null) {
        yield LineDiff.ellipsis();
        return;
      }
      var length = max(
        op.sourceEnd - op.sourceStart,
        op.targetEnd - op.targetStart,
      );
      for (var i = 0; i < length; i++) {
        int? leftLineNum;
        int? rightLineNum;
        String leftLine = '';
        String rightLine = '';

        if (op.sourceStart + i < op.sourceEnd) {
          leftLineNum = op.sourceStart + i + 1;
          leftLine = expectedLines[op.sourceStart + i];
        }

        if (op.targetStart + i < op.targetEnd) {
          rightLineNum = op.targetStart + i + 1;
          rightLine = actualLines[op.targetStart + i];
        }

        yield LineDiff(
          leftLineNumber: leftLineNum,
          rightLineNumber: rightLineNum,
          left: leftLine,
          right: rightLine,
          operationType: op.type,
        );
      }
    }).toList();
    return lineDiffs;
  }
}
