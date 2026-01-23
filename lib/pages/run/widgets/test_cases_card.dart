import 'package:clear_judge/widgets/control_card.dart';
import 'package:clear_judge/widgets/dashed_drop_zone.dart';
import 'package:flutter/material.dart';
import 'package:pasteboard/pasteboard.dart';
import 'package:provider/provider.dart';

import '../providers/test_cases_provider.dart';

class TestCasesCard extends StatelessWidget {
  const TestCasesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final hasCases = context.select<TestCasesProvider, bool>(
      (provider) =>
          provider.pairedCases.isNotEmpty ||
          provider.orphanCases.isNotEmpty ||
          provider.unknownFiles.isNotEmpty,
    );
    return ControlCard(
      title: 'Test Data',
      icon: Icons.folder_zip_outlined,
      actions: [
        // 选择文件
        IconButton(
          onPressed: () {
            context.read<TestCasesProvider>().pickFiles();
          },
          tooltip: "Select Test Case Files",
          icon: const Icon(Icons.file_open_outlined, size: 18),
        ),
        // 粘贴
        IconButton(
          onPressed: () async {
            final files = await Pasteboard.files();
            if (!context.mounted) return;
            await context.read<TestCasesProvider>().addFiles(files);
          },
          tooltip: "Paste from Clipboard (files or zip)",
          icon: const Icon(Icons.content_paste_go, size: 18),
        ),
        // 清空
        if (hasCases)
          IconButton(
            onPressed: () => context.read<TestCasesProvider>().clear(),
            icon: const Icon(Icons.delete_outlined, size: 20),
            color: Theme.of(context).colorScheme.error,
            tooltip: "Clear All",
          ),
      ],
      footer: TestCasesFooter(),
      child: TestCaseSelectCardBody(),
    );
  }
}

class TestCaseSelectCardBody extends StatelessWidget {
  const TestCaseSelectCardBody({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DashedDropZone(
      onDragDone: (detail) async {
        final files = detail.files.map((f) => f.path).toList();
        await context.read<TestCasesProvider>().addFiles(files);
      },

      child: Consumer<TestCasesProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final pairedCount = provider.pairedCases.length;
          final orphanCount = provider.orphanCases.length;
          final unknownCount = provider.unknownFiles.length;
          final hasCases =
              pairedCount > 0 || orphanCount > 0 || unknownCount > 0;

          return InkWell(
            onTap: () => provider.pickFiles(),
            child: Center(
              child: hasCases
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "$pairedCount",
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                            height: 1,
                          ),
                        ),
                        Text(
                          "Pairs Ready",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        if (orphanCount > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              "$orphanCount orphans unmatched",
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.error,
                              ),
                            ),
                          ),
                        if (unknownCount > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              "$unknownCount unknown files",
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.outline,
                              ),
                            ),
                          ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_zip_outlined,
                          size: 48,
                          color: colorScheme.primary.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Click / Drop / Paste to add test cases",
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "Supports zip files or input/output pairs",
                          style: TextStyle(
                            color: colorScheme.outline,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}

class TestCasesFooter extends StatelessWidget {
  const TestCasesFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Selector<TestCasesProvider, bool>(
      selector: (_, p) => p.pairedCases.isNotEmpty || p.orphanCases.isNotEmpty,
      builder: (_, hasCases, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          color: colorScheme.surfaceContainer,
          child: Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () =>
                      context.read<TestCasesProvider>().pickFiles(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text("Add"),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
              if (hasCases) ...[
                const VerticalDivider(width: 8, indent: 4, endIndent: 4),
                IconButton(
                  onPressed: () => context.read<TestCasesProvider>().clear(),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  tooltip: "Clear All",
                  style: IconButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
