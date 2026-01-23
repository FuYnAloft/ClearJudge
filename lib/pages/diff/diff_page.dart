import 'dart:math' show pi;

import 'package:clear_judge/models/diff/diff_result.dart';
import 'package:clear_judge/models/test_case.dart';
import 'package:clear_judge/pages/diff/widgets/side_by_side_diff_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'widgets/diff_page_header.dart';

class _DiffViewController extends ChangeNotifier {
  // 控制DiffView宽度
  int _narrowLevel = 0;
  _DiffViewController();
  bool get isNarrow => _narrowLevel > 0;
  int get centerFlex => switch (_narrowLevel) {
    0 => 1,
    1 => 2,
    2 => 6,
    _ => 1,
  };
  void nextNarrowLevel() {
    _narrowLevel = (_narrowLevel + 1) % 3;
    notifyListeners();
  }

  // 控制是否显示上下文差异
  bool _isContextDiff = false;
  bool get isContextDiff => _isContextDiff;
  void toggleDiffType() {
    _isContextDiff = !_isContextDiff;
    notifyListeners();
  }
}

class DiffPage extends StatelessWidget {
  final TestCase testCase;
  final DiffResult? diffResult;
  final String? errorMessage;

  const DiffPage({
    super.key,
    required this.testCase,
    required this.diffResult,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final rejectMessage = diffResult?.rejectMessage;

    return _escapeHotkeyWrap(
      context,
      MediaQuery(
        data: media.copyWith(padding: media.padding.copyWith(top: 8)),
        child: ChangeNotifierProvider(
          create: (_) => _DiffViewController(),
          child: Scaffold(
            appBar: AppBar(
              title: Text('Diff result on test case # ${testCase.name}'),
            ),
            floatingActionButton: Consumer<_DiffViewController>(
              builder: (context, p, child) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      FloatingActionButton(
                        heroTag: 'fab1',
                        onPressed: () => p.toggleDiffType(),
                        tooltip: p.isContextDiff
                            ? 'Show Full Diff'
                            : 'Show Context Diff',
                        child: Icon(
                          p.isContextDiff
                              ? Icons.subject_rounded
                              : Icons.short_text_rounded,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      FloatingActionButton(
                        heroTag: 'fab2',
                        onPressed: () => p.nextNarrowLevel(),
                        tooltip: p.isNarrow ? 'Expand View' : 'Narrow View',
                        child: Transform.rotate(
                          angle: pi / 2,
                          child: Icon(
                            p.isNarrow
                                ? Icons.expand_rounded
                                : Icons.compress_rounded,
                            size: 30,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            body: Center(
              child: Column(
                children: [
                  // header区
                  DiffPageHeader(testCase: testCase, diffResult: diffResult),
                  // 错误信息显示区
                  if (errorMessage != null)
                    Flexible(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const .symmetric(
                            vertical: 30,
                            horizontal: 10,
                          ),
                          child: SelectableText(
                            errorMessage!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: .bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ),
                    ),

                  // diff拒绝信息显示区
                  if (rejectMessage != null)
                    Center(
                      child: Padding(
                        padding: const .symmetric(vertical: 8),
                        child: Text(
                          'Diff was rejected because: ${rejectMessage.message}${(rejectMessage.rejectButSame ? '\n(but contents are the same)' : '')}',
                          textAlign: .center,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: .bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ),

                  // 差异对比视图
                  if (diffResult != null)
                    Expanded(
                      child: Consumer<_DiffViewController>(
                        builder: (_, p, _) {
                          return Row(
                            children: [
                              if (p.isNarrow) const Spacer(flex: 1),
                              Expanded(
                                flex: p.centerFlex,
                                child: SideBySideDiffView(
                                  key: PageStorageKey('diff-view'),
                                  diffLines: p._isContextDiff
                                      ? diffResult!.contextDiffs
                                      : diffResult!.fullDiffs,
                                ),
                              ),
                              if (p.isNarrow) const Spacer(flex: 1),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _escapeHotkeyWrap(BuildContext context, Widget content) {
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.escape): _PopIntent(),
      },
      child: Actions(
        actions: {
          _PopIntent: CallbackAction<_PopIntent>(
            onInvoke: (intent) {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true, // 非常关键！
          child: content,
        ),
      ),
    );
  }
}

class _PopIntent extends Intent {
  const _PopIntent();
}
