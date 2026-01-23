import 'dart:convert';
import 'dart:io';
import 'package:clear_judge/models/diff/diff_result.dart';
import 'package:clear_judge/models/test_case.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_dir/open_dir.dart';
import 'package:path/path.dart' as p;

class DiffPageHeader extends StatefulWidget {
  final TestCase testCase;
  final DiffResult? diffResult;

  const DiffPageHeader({super.key, required this.testCase, this.diffResult});

  @override
  State<DiffPageHeader> createState() => _DiffPageHeaderState();
}

class _DiffPageHeaderState extends State<DiffPageHeader> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final testCase = widget.testCase;
    final diffResult = widget.diffResult;
    final scheme = Theme.of(context).colorScheme;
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
                    context,
                    icon: Icon(Icons.input_rounded, color: Colors.blue),
                    label: 'input',
                    title: 'Input: ${testCase.inputFileName}',
                    filePath: testCase.inputPath,
                    onContentRequest: testCase.inputPath != null
                        ? () async {
                            if (testCase.inputPath == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Unknown error.')),
                              );
                              return null;
                            }
                            final file = File(testCase.inputPath!);
                            if (await file.exists()) {
                              return await file.readAsString();
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Input file does not exist: ${testCase.inputPath}',
                                  ),
                                ),
                              );
                            }
                            return null;
                          }
                        : null,
                  ),
                ),
                Divider(height: 1, color: scheme.outlineVariant),
                SizedBox(
                  height: 60,
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildFileInfo(
                          context,
                          icon: Icon(
                            Icons.fact_check_outlined,
                            color: Colors.green,
                          ),
                          label: 'expected',
                          title: 'Expected output: ${testCase.expectFileName}',
                          filePath: testCase.expectPath,
                          onContentRequest: testCase.expectPath != null
                              ? () async {
                                  if (diffResult?.originalExpected != null) {
                                    return diffResult!.originalExpected;
                                  }
                                  if (testCase.expectPath == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Unknown error.')),
                                    );
                                    return null;
                                  }
                                  final file = File(testCase.expectPath!);
                                  if (await file.exists()) {
                                    return await file.readAsString();
                                  }
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Expected output file does not exist: ${testCase.expectPath}',
                                        ),
                                      ),
                                    );
                                  }
                                  return null;
                                }
                              : null,
                        ),
                      ),
                      VerticalDivider(width: 1, color: scheme.outlineVariant),
                      Expanded(
                        child: _buildFileInfo(
                          context,
                          icon: Icon(Icons.output_outlined, color: Colors.red),
                          label: 'actual',
                          title: 'Actual Output',
                          onContentRequest: diffResult?.originalActual != null
                              ? () async => diffResult!.originalActual
                              : null,
                          saveNameSuggestion: '${testCase.name}_actual.txt',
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

  Widget _buildFileInfo(
    BuildContext context, {
    Icon icon = const Icon(Icons.insert_drive_file),
    String? label,
    String title = '',
    String? filePath,
    Future<String?> Function()? onContentRequest,
    String? saveNameSuggestion,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: .symmetric(vertical: 8, horizontal: 16),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: .center,
              crossAxisAlignment: .start,
              children: [
                if (label != null)
                  Text(
                    label,
                    style: textTheme.labelSmall?.copyWith(
                      fontFamily: 'monospace',
                      color: colorScheme.outline,
                      height: 0.75,
                    ),
                    overflow: .ellipsis,
                  ),
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: .w600,
                  ),
                  overflow: .ellipsis,
                ),
              ],
            ),
          ),
          if (filePath != null)
            IconButton(
              onPressed: () async {
                if (!await File(filePath).exists()) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('File does not exist: $filePath')),
                  );
                  return;
                }
                await OpenDir().openNativeDir(
                  path: p.dirname(filePath),
                  highlightedFileName: p.basename(filePath),
                );
              },
              icon: Icon(Icons.open_in_new_rounded),
              tooltip: 'Open in file explorer',
            ),
          if (onContentRequest != null)
            IconButton(
              onPressed: () async {
                final content = await onContentRequest();
                if (content != null) {
                  await Clipboard.setData(ClipboardData(text: content));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Copied to clipboard')),
                  );
                }
              },
              icon: Icon(Icons.copy_all_rounded),
              tooltip: 'Copy to clipboard',
            ),
          if (saveNameSuggestion != null && onContentRequest != null)
            IconButton(
              onPressed: () async {
                final content = await onContentRequest();
                if (content == null) return;
                String? outputFile = await FilePicker.platform.saveFile(
                  dialogTitle: 'Save as...',
                  fileName: saveNameSuggestion,
                  bytes: utf8.encode(content),
                  lockParentWindow: true,
                );
                if (outputFile != null) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Saved to $outputFile')),
                  );
                }
              },
              icon: Icon(Icons.save_rounded),
              tooltip: 'Save as...',
            ),
        ],
      ),
    );
  }
}
