import 'package:clear_judge/models/diff/diff_result.dart';
import 'package:clear_judge/models/test_case.dart';
import 'package:clear_judge/pages/diff/widgets/side_by_side_diff_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'widgets/diff_page_header.dart';

class DiffPage extends StatefulWidget {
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
  State<DiffPage> createState() => _DiffPageState();
}

class _DiffPageState extends State<DiffPage> {
  bool isContextDiff = false;
  int contextLines = 3;

  @override
  Widget build(BuildContext context) {
    final testCase = widget.testCase;
    final diffResult = widget.diffResult;
    final rejectMessage = widget.diffResult?.rejectMessage;

    return _escapeHotkeyWrap(
      Scaffold(
        appBar: AppBar(
          title: Text('Diff result on test case # ${testCase.name}'),
        ),
        body: Center(
          child: Column(
            children: [
              // header区
              DiffPageHeader(testCase: testCase, diffResult: diffResult),
              // 错误信息显示区
              if (widget.errorMessage != null)
                Flexible(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const .symmetric(vertical: 30, horizontal: 10),
                      child: SelectableText(
                        widget.errorMessage!,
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
                  child: SideBySideDiffView(
                    diffLines: isContextDiff
                        ? diffResult.contextDiffs
                        : diffResult.fullDiffs,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _escapeHotkeyWrap(Widget content) {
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
