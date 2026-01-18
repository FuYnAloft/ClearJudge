import 'package:clear_judge/models/diff/diff_result.dart';
import 'package:clear_judge/models/test_case.dart';
import 'package:clear_judge/pages/diff/widgets/side_by_side_diff_view.dart';
import 'package:flutter/material.dart';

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

    return Scaffold(
      appBar: AppBar(title: Text('Diff result on test case #${testCase.name}')),
      body: Column(
        children: [
          if (widget.errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SelectableText(
                widget.errorMessage!,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: .bold,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          if (diffResult != null)
            Expanded(
              child: SideBySideDiffView(diffLines: diffResult.fullDiffs),
            ),
        ],
      ),
    );
  }
}
