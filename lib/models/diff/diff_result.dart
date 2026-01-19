import 'dart:math';

import 'package:more/diff.dart';

import 'diff_reject.dart';
import 'diff_line.dart';

class DiffResult {
  final List<String> expectedLines;
  final List<String> actualLines;
  final String? originalExpected;
  final String? originalActual;
  final DiffRejectMessage? rejectMessage;
  late final SequenceMatcher<String>? _matcher;

  DiffResult._internal(
    this.expectedLines,
    this.actualLines,
    this.originalExpected,
    this.originalActual,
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
        originalExpected: expected,
        originalActual: actual,
      );
    }

    return DiffResult._internal(
      expectedLines,
      actualLines,
      expected,
      actual,
      null,
    );
  }

  DiffResult.reject(
    DiffRejectMessage rejectMessage, {
    String? originalExpected,
    String? originalActual,
  }) : this._internal(
         const [],
         const [],
         originalExpected,
         originalActual,
         rejectMessage,
       );

  bool get isRejected => rejectMessage != null;

  List<DiffLine>? _fullDiffs;

  List<DiffLine>? _contextDiffs;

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

  List<DiffLine> get fullDiffs => _fullDiffs ??= _getLineDiffs();

  List<DiffLine> get contextDiffs =>
      _contextDiffs ??= _getLineDiffs(contextLines);

  List<DiffLine> _getLineDiffs([int context = -1]) {
    if (_matcher == null || isRejected) {
      return [];
    }
    Iterable<Operation?> ops = context >= 0
        ? _matcher
              .groupedOperations(context: context)
              .expand((g) => [...g, null]) // null表示省略号
        : _matcher.operations;
    List<DiffLine> lineDiffs = ops.expand((op) sync* {
      if (op == null) {
        yield DiffLine.ellipsis();
        return;
      }
      final length = max(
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

        yield DiffLine(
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

  @override
  String toString() {
    return fullDiffs.join("\n");
  }
}
