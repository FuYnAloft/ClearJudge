@TestOn('linux || mac-os')
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:clear_judge/models/run_status.dart';
import 'package:clear_judge/services/local_runner.dart';
import 'package:flutter_test/flutter_test.dart';

bool _isAlive(int pid) {
  // ps 对不存在的 PID 退出码非 0；僵尸进程（状态以 Z 开头）视为已结束
  final res = Process.runSync('ps', ['-o', 'stat=', '-p', '$pid']);
  final stat = (res.stdout as String).trim();
  return res.exitCode == 0 && stat.isNotEmpty && !stat.startsWith('Z');
}

Future<void> _expectDead(List<int> pids) async {
  for (var i = 0; i < 30; i++) {
    if (!pids.any(_isAlive)) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  final alive = pids.where(_isAlive).toList();
  // 不留垃圾进程
  for (final pid in alive) {
    Process.killPid(pid, ProcessSignal.sigkill);
  }
  fail('超时 3 秒后进程仍在运行: $alive');
}

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('clear_judge_kill_test_');
  });

  tearDown(() {
    tempDir.deleteSync(recursive: true);
  });

  test('超时后被测进程被杀掉', () async {
    final pidFile = File('${tempDir.path}/pid');
    final result = await executeCommandWithInput(
      'sh',
      ['-c', 'echo \$\$ > "${pidFile.path}"; exec sleep 300'],
      Uint8List(0),
      timeout: const Duration(seconds: 1),
    );
    expect(result.stat, RunStatus.timeout);

    final pid = int.parse(pidFile.readAsStringSync().trim());
    await _expectDead([pid]);
  });

  test('超时后被测进程派生的子进程也被杀掉', () async {
    final pidFile = File('${tempDir.path}/pids');
    // sh 自己、一个后台子进程，再加一个前台子进程
    final result = await executeCommandWithInput(
      'sh',
      [
        '-c',
        'echo \$\$ > "${pidFile.path}"; '
            'sleep 300 & echo \$! >> "${pidFile.path}"; '
            'sleep 300; echo unreachable',
      ],
      Uint8List(0),
      timeout: const Duration(seconds: 1),
    );
    expect(result.stat, RunStatus.timeout);

    final pids = pidFile
        .readAsLinesSync()
        .map((l) => int.parse(l.trim()))
        .toList();
    expect(pids, hasLength(2));
    await _expectDead(pids);
  });
}
