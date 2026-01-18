import 'dart:async';
import 'dart:io' show FileSystemEntity;

import 'package:clear_judge/providers/judge_execution_provider.dart';
import 'package:clear_judge/providers/run_config_provider.dart';
import 'package:clear_judge/providers/source_provider.dart';
import 'package:clear_judge/providers/test_cases_provider.dart';
import 'package:clear_judge/widgets/control_card.dart';
import 'package:clear_judge/widgets/dashed_drop_zone.dart';
import 'package:clear_judge/widgets/dialogs/rename_dialog.dart';
import 'package:clear_judge/widgets/multi_segment_progress.dart';
import 'package:clear_judge/widgets/provider_action.dart';
import 'package:clear_judge/widgets/runner_config_form.dart';
import 'package:flutter/material.dart';

import 'package:clear_judge/widgets/case_monitor_card.dart';
import 'package:pasteboard/pasteboard.dart';
import 'package:provider/provider.dart';

// === 主运行页面 ===
class RunPage extends StatelessWidget {
  const RunPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      body: CustomScrollView(
        slivers: [
          // === 1. 安全区避让 ===
          SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.of(context).padding.top),
          ),

          // === 2. Top Control Deck (输入与配置区) ===
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              height: 400,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1.1 Source Code (占 2 份宽)
                  Expanded(flex: 3, child: SourceCodeCard()),
                  const SizedBox(width: 16),
                  // 1.2 Test Cases (占 2 份宽)
                  Expanded(flex: 3, child: TestCasesCard()),
                  const SizedBox(width: 16),
                  // 1.3 Configuration (占 3 份宽)
                  Expanded(flex: 4, child: RunConfigCard()),
                ],
              ),
            ),
          ),

          // === 3. Action Bar (操作条) - 吸顶效果 ===
          SliverPersistentHeader(
            pinned: true,
            delegate: _ActionBarDelegate(colorScheme: colorScheme),
          ),

          // === 4. Result Matrix (结果区) ===
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: ResultMatrixSliver(),
          ),
        ],
      ),
    );
  }
}

// === 源代码选择卡片 ===
class SourceCodeCard extends StatelessWidget {
  const SourceCodeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final hasContent = context.select<SourceProvider, bool>(
      (provider) => provider.hasContent,
    );
    return ControlCard(
      title: 'Source Code',
      icon: Icons.code,
      actions: [
        // 选择文件
        IconButton(
          onPressed: () {
            context.read<SourceProvider>().pickFile();
          },
          tooltip: "Select Source File",
          icon: const Icon(Icons.file_open_outlined, size: 18),
        ),
        // 粘贴
        IconButton(
          onPressed: () async {
            final files = await Pasteboard.files();
            if (files.length > 1) {
              print('Please paste only one source file.'); // TODO: 弹出提示
              return;
            } else if (files.length == 1) {
              final path = files.first;
              final type = await FileSystemEntity.type(path);
              if (type == .file) {
                if (!context.mounted) return; // 检查上下文是否仍然有效
                context.read<SourceProvider>().setFilePath(path);
              } else {
                print('The pasted item is not a file.'); // TODO: 弹出提示
              }
              return; // 防止同时复制了文件夹和文本（例如IDEA），导致文本被认为是源代码
            }

            final text = await Pasteboard.text;
            if (text != null && text.isNotEmpty) {
              if (!context.mounted) return; // 检查上下文是否仍然有效
              context.read<SourceProvider>().setRawCode(text);
            }
          },
          tooltip: "Paste from Clipboard (file or text)",

          icon: const Icon(Icons.content_paste_go, size: 18),
        ),
        // 清空
        if (hasContent)
          IconButton(
            onPressed: context.read<SourceProvider>().clear,
            icon: const Icon(Icons.delete_outlined, size: 20),
            // 稍微大一点，因为delete图标本身比较小
            color: Theme.of(context).colorScheme.error,
            tooltip: "Clear Source",
          ),
      ],
      footer: hasContent ? SourceRenameFooter() : null,
      child: SourceCodeCardBody(),
    );
  }
}

class SourceRenameFooter extends StatelessWidget {
  const SourceRenameFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final (baseName, extension) = context
        .select<SourceProvider, (String, String)>((p) => p.fileNameParts);

    final colorScheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: colorScheme.onPrimary,
      height: 1.0,
      leadingDistribution: .even,
    );
    return Padding(
      padding: .symmetric(horizontal: 8, vertical: 0),
      child: Align(
        alignment: .centerRight,
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: .all(.circular(10)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
          child: Row(
            mainAxisSize: .min,
            children: [
              IconButton(
                padding: .all(6),
                constraints: const BoxConstraints(),
                onPressed: () async {
                  final (String, String)? result =
                      await showDialog<(String, String)>(
                        context: context,
                        builder: (context) => RenameDialog(
                          baseName: baseName,
                          extension: extension.startsWith('.')
                              ? extension.substring(1)
                              : extension,
                        ),
                      );
                  if (result != null) {
                    final (newBaseName, newExt) = result;
                    if (!context.mounted) return;
                    await context.read<SourceProvider>().renameFile(
                      name: newBaseName,
                      ext: newExt,
                    );
                  }
                },
                icon: Icon(Icons.edit, size: 14, color: colorScheme.onPrimary),
                tooltip: 'Rename Source File',
              ),
              Flexible(
                child: Text(
                  baseName,
                  style: textStyle,
                  overflow: .ellipsis,
                  maxLines: 1,
                ),
              ),
              Text(extension, style: textStyle, maxLines: 1),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}

// === 测试用例选择卡片 ===
class TestCasesCard extends StatelessWidget {
  const TestCasesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ControlCard(
      title: 'Test Data',
      icon: Icons.folder_zip_outlined,
      actions: [
        IconButton(
          onPressed: () async {
            final files = await Pasteboard.files();
            if (!context.mounted) return;
            await context.read<TestCasesProvider>().addFiles(files);
          },
          tooltip: "Paste from Clipboard (files or zip)",

          icon: const Icon(Icons.content_paste_go, size: 18),
        ),
      ],
      footer: TestCasesFooter(),
      child: TestCaseSelectCardBody(),
    );
  }
}

// === 运行配置卡片 ===
class RunConfigCard extends StatelessWidget {
  const RunConfigCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ControlCard(
      title: 'Runner Config',
      icon: Icons.tune,
      footer: ConcurrencySlider(),
      child: RunnerConfigForm(),
    );
  }
}

// --- 源代码选择卡片的主体 ---
class SourceCodeCardBody extends StatelessWidget {
  const SourceCodeCardBody({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DashedDropZone(
      onDragDone: (detail) async {
        final files = detail.files.map((f) => f.path).toList();
        if (files.length > 1) {
          print('Please drag and drop only one source file.'); // TODO: 弹出提示
          return;
        } else if (files.length == 1) {
          final path = files.first;
          final type = await FileSystemEntity.type(path);
          if (type == .file) {
            if (!context.mounted) return; // 检查上下文是否仍然有效
            context.read<SourceProvider>().setFilePath(path);
          } else {
            print('The dragged item is not a file.'); // TODO: 弹出提示
          }
          return;
        }
      },
      child: Consumer<SourceProvider>(
        builder: (context, provider, _) {
          final hasContent = provider.hasContent;

          // 如果没有文件，显示点击上传样式
          if (!hasContent) {
            return InkWell(
              onTap: () => provider.pickFile(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.upload_file,
                    size: 48,
                    color: colorScheme.primary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Click to select source",
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "Supports .cpp, .py, .java, etc.",
                    style: TextStyle(color: colorScheme.outline, fontSize: 11),
                  ),
                ],
              ),
            );
          }

          // 如果有文件，显示文件信息
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 56,
                  color: colorScheme.secondary,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    provider.fileName,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// --- 测试用例选择卡片主体 ---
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
          final hasCases = pairedCount > 0 || orphanCount > 0;

          return InkWell(
            onTap: () => provider.pickFiles(), // 点击空白处也能加文件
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
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.folder_zip_outlined,
                          size: 48,
                          color: colorScheme.outline.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "No Test Cases",
                          style: TextStyle(color: colorScheme.outline),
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

// --- 测试用例选择卡片底部栏 ---
class TestCasesFooter extends StatelessWidget {
  const TestCasesFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ProviderAction<TestCasesProvider, bool>(
      selector: (provider) =>
          provider.pairedCases.isNotEmpty || provider.orphanCases.isNotEmpty,
      builder: (context, hasCases, notifier) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          color: colorScheme.surfaceContainer,
          child: Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () => notifier.pickFiles(),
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
                  onPressed: () => notifier.clear(),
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

// --- 运行配置卡片底部栏：并发滑动条 ---
class ConcurrencySlider extends StatelessWidget {
  const ConcurrencySlider({super.key});

  @override
  Widget build(BuildContext context) {
    final concurrency = context.select<RunConfigProvider, int>(
      (p) => p.concurrencyLimit,
    );

    return Row(
      children: [
        const SizedBox(width: 16),
        const Icon(Icons.speed_rounded, size: 16),
        Text(" CONCURRENCY", style: Theme.of(context).textTheme.labelMedium),
        Expanded(
          child: Slider(
            value: concurrency.toDouble(),
            min: 1,
            max: 16,
            divisions: 15,
            label: "$concurrency",
            onChanged: (value) {
              context.read<RunConfigProvider>().updateConcurrencyLimit(
                value.toInt(),
              );
            },
          ),
        ),
      ],
    );
  }
}

// === ActionBar吸顶委托 ===
class _ActionBarDelegate extends SliverPersistentHeaderDelegate {
  final ColorScheme colorScheme;

  const _ActionBarDelegate({required this.colorScheme});

  @override
  double get minExtent => 80.0; // 最小高度

  @override
  double get maxExtent => 80.0; // 最大高度

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: colorScheme.surface,
      child: Column(
        children: [
          // ActionBar内容
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: [
                  // 状态文本
                  SummaryText(),
                  const Spacer(),
                  // 清除按钮
                  ClearButton(),
                  const SizedBox(width: 12),
                  // 运行按钮
                  RunButton(),
                ],
              ),
            ),
          ),
          // 进度条
          SummaryIndicator(),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return oldDelegate != this;
  }
}

// --- Action Bar 左侧的提示文本 ---
class SummaryText extends StatelessWidget {
  const SummaryText({super.key});

  (String hint, String detail) getSummary(BuildContext context) {
    final isRunning = context.select<JudgeExecutionProvider, bool>(
      (p) => p.isRunning,
    );
    if (isRunning) {
      final finished = context.select<JudgeExecutionProvider, int>(
        (p) => p.finishedCount,
      );
      final total = context.select<JudgeExecutionProvider, int>(
        (p) => p.casesCount,
      );
      return ('Judging in progress', '$finished / $total cases finished');
    }

    final sourceOk = context.select<SourceProvider, bool>((p) => p.hasContent);
    if (!sourceOk) {
      return ('Not ready to judge', 'No source code');
    }

    final configOk = context.select<RunConfigProvider, bool>(
      (p) => p.selectedProfile != null,
    );
    if (!configOk) {
      return ('Not ready to judge', 'No runner profile selected');
    }

    final casesOk = context.select<TestCasesProvider, bool>(
      (p) => p.pairedCases.isNotEmpty,
    );
    if (!casesOk) {
      return ('Not ready to judge', 'No test cases loaded');
    }

    final isFinished = context.select<JudgeExecutionProvider, bool>(
      (p) => p.casesCount > 0,
    );
    if (isFinished) {
      final summary = context.select<JudgeExecutionProvider, Summary>(
        (p) => p.summary,
      );
      final accepted = summary.ac;
      final total = summary.total;
      return ('Judgment completed', 'Accepted: $accepted / $total');
    }

    final casesPaired = context.select<TestCasesProvider, int>(
      (p) => p.pairedCases.length,
    );
    return ('Ready to judge', '$casesPaired Test Cases loaded');
  }

  @override
  Widget build(BuildContext context) {
    final (hint, detail) = getSummary(context);
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          hint,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: colorScheme.secondary,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(detail, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

// --- Action Bar 右侧的运行按钮 ---
class RunButton extends StatelessWidget {
  const RunButton({super.key});

  @override
  Widget build(BuildContext context) {
    // 获取每个provider的准备状态
    final sourceOk = context.select<SourceProvider, bool>((p) => p.hasContent);
    final casesOk = context.select<TestCasesProvider, bool>(
      (p) => p.pairedCases.isNotEmpty,
    );
    final configOk = context.select<RunConfigProvider, bool>(
      (p) => p.selectedProfile != null,
    );
    final canRun = sourceOk && casesOk && configOk;

    final isRunning = context.select<JudgeExecutionProvider, bool>(
      (p) => p.isRunning,
    );
    final judgeProvider = context.read<JudgeExecutionProvider>();
    return FilledButton.icon(
      onPressed: isRunning
          ? () => judgeProvider.cancelAll()
          : canRun
          ? () {
              unawaited(
                judgeProvider.startJudge(
                  sourceProvider: context.read<SourceProvider>(),
                  casesProvider: context.read<TestCasesProvider>(),
                  configProvider: context.read<RunConfigProvider>(),
                ),
              );
            }
          : null,
      icon: Icon(isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded),
      label: Text(isRunning ? "STOP JUDGE" : "RUN JUDGE"),
    );
  }
}

// --- Action Bar 右侧的清除按钮 ---
class ClearButton extends StatelessWidget {
  const ClearButton({super.key});

  @override
  Widget build(BuildContext context) {
    final canClear = context.select<JudgeExecutionProvider, bool>(
      (p) => p.items.isNotEmpty && !p.isRunning,
    );
    if (canClear) {
      return FilledButton.icon(
        onPressed: () {
          context.read<JudgeExecutionProvider>().clear();
        },
        icon: const Icon(Icons.delete_outline_rounded),
        label: const Text("CLEAR"),
      );
    }
    return SizedBox.shrink();
  }
}

// --- Action Bar 底部的进度条 ---
class SummaryIndicator extends StatelessWidget {
  const SummaryIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final summay = context.select<JudgeExecutionProvider, Summary>(
      (p) => p.summary,
    );
    return MultiSegmentProgress(
      animationCurve: Curves.easeOut,
      animationDuration: Duration(milliseconds: 400),
      total: summay.total, // MultiSegmentProgress里面会处理 total 为 0 的情况
      segments: [
        .new(value: summay.ac, color: Colors.green),
        .new(value: summay.wa, color: Colors.red),
        .new(value: summay.tle, color: Colors.orange),
        .new(value: summay.re, color: Colors.purple),
      ],
    );
  }
}

// === 结果矩阵 Sliver ===
class ResultMatrixSliver extends StatelessWidget {
  const ResultMatrixSliver({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<JudgeExecutionProvider>(
      builder: (context, provider, child) {
        final items = provider.items;

        if (items.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Container(
              alignment: Alignment.center,
              child: const Text("Waiting for run..."),
            ),
          );
        }

        return SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 230,
            childAspectRatio: 1.5,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final item = items[index];
            return CaseMonitorCard(
              name: item.testCase.name,
              status: item.status,
              timeUsed: item.timeUsed,
              memoryUsedBytes: item.memoryUsedBytes,
              errorMessage: item.errorMessage ?? item.diff?.toString(),
              // TODO: 实现 Diff 界面后这里只显示简报
              onTap: (item.diff != null)
                  ? () {
                      print(item.diff); // TODO: 真正实现查看 Diff 界面
                    }
                  : null,
            );
          }, childCount: items.length),
        );
      },
    );
  }
}
