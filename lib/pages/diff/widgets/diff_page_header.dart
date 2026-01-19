import 'package:clear_judge/models/test_case.dart';
import 'package:flutter/material.dart';

class DiffPageHeader extends StatefulWidget {
  final TestCase testCase;

  const DiffPageHeader({super.key, required this.testCase});

  @override
  State<DiffPageHeader> createState() => _DiffPageHeaderState();
}

class _DiffPageHeaderState extends State<DiffPageHeader> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = Theme.of(context).colorScheme;
    final testCase = widget.testCase;
    // 输入文件信息
    return Ink(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          AnimatedAlign(
            heightFactor: _isExpanded ? 1.0 : 0.0,
            alignment: .bottomCenter,
            duration: Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            child: Column(
              children: [
                SizedBox(
                  height: 60,
                  child: _buildFileInfo(
                    theme: theme,
                    label: 'input',
                    title: 'Input: ${testCase.inputFileName}',
                    icon: Icon(Icons.input_rounded, color: Colors.blue),
                  ),
                ),
                Divider(height: 1, color: scheme.outlineVariant),
                SizedBox(
                  height: 60,
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildFileInfo(
                          theme: theme,
                          label: 'expected',
                          title: 'Expected output: ${testCase.expectFileName}',
                          icon: Icon(
                            Icons.fact_check_outlined,
                            color: Colors.green,
                          ),
                        ),
                      ),
                      VerticalDivider(width: 1, color: scheme.outlineVariant),
                      Expanded(
                        child: _buildFileInfo(
                          theme: theme,
                          label: 'actual',
                          title: 'Actual Output',
                          icon: Icon(Icons.output_outlined, color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: scheme.outlineVariant),
              ],
            ),
          ),
          SizedBox(
            width: .infinity,
            height: 16,
            child: InkWell(
              child: OverflowBox(
                maxHeight: 40,
                alignment: .center,
                child: AnimatedRotation(
                  turns: _isExpanded ? 0 : 0.5,
                  duration: Duration(milliseconds: 400),
                  child: Icon(Icons.keyboard_arrow_up, color: scheme.outline),
                ),
              ),
              onTap: () => setState(() {
                _isExpanded = !_isExpanded;
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileInfo({
    required ThemeData theme,
    Icon icon = const Icon(Icons.insert_drive_file),
    String? label,
    String title = '',
  }) => Padding(
    padding: .symmetric(vertical: 8, horizontal: 16),
    child: Row(
      children: [
        icon,
        const SizedBox(width: 8),
        Column(
          mainAxisAlignment: .center,
          crossAxisAlignment: .start,
          children: [
            if (label != null)
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontFamily: 'monospace',
                  color: theme.colorScheme.outline,
                  height: 0.75,
                ),
              ),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: 'monospace',
                fontWeight: .w600,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
