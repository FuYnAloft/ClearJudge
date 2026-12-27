import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:clear_judge/models/diff/diff_reject.dart';
import 'package:clear_judge/models/diff/diff_result.dart';
import 'package:clear_judge/models/judge_result.dart';
import 'package:clear_judge/models/judge_status.dart';
import 'package:clear_judge/models/run_result.dart';
import 'package:clear_judge/services/judger_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  final judger = JudgerService();

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('clear_judge_test_');
  });

  tearDown(() {
    tempDir.deleteSync(recursive: true);
  });

  /// 把 [expected] 写成预期输出文件，用 [actual] 当作程序的 stdout 去评测
  Future<JudgeResult> judgeBytes(List<int> expected, List<int> actual) {
    final expectFile = File('${tempDir.path}/case.out')
      ..writeAsBytesSync(expected);
    final runResult = RunResult(
      .success,
      0,
      Uint8List.fromList(actual),
      Uint8List(0),
    );
    return judger.judge(runResult, expectFile.path);
  }

  Future<JudgeResult> judgeText(String expected, String actual) =>
      judgeBytes(utf8.encode(expected), utf8.encode(actual));

  group('文本输出', () {
    test('完全相同判 AC', () async {
      final result = await judgeText('1\n2\n3\n', '1\n2\n3\n');
      expect(result.status, JudgeStatus.accepted);
    });

    test('行尾空白、末尾空行和 CRLF 不影响结果', () async {
      final result = await judgeText('1 2\n3\n', '1 2  \r\n3\r\n\r\n');
      expect(result.status, JudgeStatus.accepted);
    });

    test('内容不同判 WA', () async {
      final result = await judgeText('1\n2\n3\n', '1\n2\n4\n');
      expect(result.status, JudgeStatus.wrongAnswer);
    });

    test('行数不同判 WA', () async {
      final result = await judgeText('1\n2\n3\n', '1\n2\n');
      expect(result.status, JudgeStatus.wrongAnswer);
    });

    test('行相同但顺序不同判 WA', () async {
      // 例如排序题把结果倒着输出
      final result = await judgeText('1\n2\n3\n', '3\n2\n1\n');
      expect(result.status, JudgeStatus.wrongAnswer);
      expect(result.diff!.isSame, isFalse);
    });

    test('只交换两行判 WA', () async {
      final result = await judgeText('YES\nNO\nYES\n', 'YES\nYES\nNO\n');
      expect(result.status, JudgeStatus.wrongAnswer);
    });
  });

  group('超过最大行数', () {
    final manyLines = List.generate(10001, (i) => '$i').join('\n');

    test('内容相同判 AC，diff 标记为拒绝但相同', () async {
      final result = await judgeText(manyLines, '$manyLines\n');
      expect(result.status, JudgeStatus.accepted);
      expect(result.diff!.isRejected, isTrue);
      expect(result.diff!.rejectMessage!.reason, DiffRejectReason.tooLarge);
      expect(result.diff!.rejectMessage!.rejectButSame, isTrue);
    });

    test('内容不同判 WA', () async {
      final result = await judgeText(manyLines, '$manyLines\nextra\n');
      expect(result.status, JudgeStatus.wrongAnswer);
      expect(result.diff!.rejectMessage!.rejectButSame, isFalse);
    });
  });

  group('无法按 UTF-8 解码的输出', () {
    // 0xFF 不可能出现在合法的 UTF-8 里
    const binary = [0xFF, 0xFE, 0x00, 0x01, 0x0A];

    test('逐字节相同判 AC', () async {
      final result = await judgeBytes(binary, binary);
      expect(result.status, JudgeStatus.accepted);
      expect(result.diff!.rejectMessage!.reason, DiffRejectReason.binary);
      expect(result.diff!.rejectMessage!.rejectButSame, isTrue);
    });

    test('字节不同判 WA', () async {
      final result = await judgeBytes(binary, [0xFF, 0xFE, 0x00, 0x02, 0x0A]);
      expect(result.status, JudgeStatus.wrongAnswer);
    });
  });

  group('DiffResult', () {
    test('顺序不同时 isSame 为 false，且 diff 里有差异行', () {
      final diff = DiffResult('a\nb\n', 'b\na\n');
      expect(diff.isSame, isFalse);
      expect(
        diff.fullDiffs.any((l) => l.hasLeftMinus || l.hasRightPlus),
        isTrue,
      );
    });
  });
}
