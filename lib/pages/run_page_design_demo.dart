import 'package:clear_judge/providers/judge_execution_provider.dart';
import 'package:clear_judge/providers/run_config_provider.dart';
import 'package:clear_judge/providers/source_provider.dart';
import 'package:clear_judge/providers/test_cases_provider.dart';
import 'package:clear_judge/widgets/runner_config_form.dart';
import 'package:flutter/material.dart';

import 'package:clear_judge/widgets/case_monitor_card.dart';
import 'package:provider/provider.dart';

class RunPageDesignDemo extends StatelessWidget {
  const RunPageDesignDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // === 1. 安全区避让 ===
          SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.of(context).padding.top),
          ),

          // === 2. Top Control Deck (输入与配置区) ===
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              height: 320,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1.1 Source Code (占 3 份宽)
                  Expanded(
                    flex: 3,
                    child: _ControlCard(
                      title: 'Source Code',
                      icon: Icons.code,
                      child: SourceSelectCard(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // 1.2 Test Cases (占 2 份宽)
                  Expanded(
                    flex: 2,
                    child: _ControlCard(
                      title: 'Test Data',
                      icon: Icons.folder_zip_outlined,
                      child: TestCaseSelectCard(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // 1.3 Configuration (占 2 份宽)
                  Expanded(
                    flex: 2,
                    child: _ControlCard(
                      title: 'Runner Config',
                      icon: Icons.tune,
                      child: RunnerConfigForm(),
                    ),
                  ),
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
            sliver: Consumer<JudgeExecutionProvider>(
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
                      errorMessage: item.errorMessage,
                      onTap: item.status.needsDetails
                          ? () {
                              // Show Dialog with item.errorMessage
                            }
                          : null,
                    );
                  }, childCount: items.length),
                );
              },
            ),
          ),
        ],
      ),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Ready to judge",
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: colorScheme.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        "20 Test Cases loaded",
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const Spacer(),
                  // 运行按钮
                  Consumer4<
                    JudgeExecutionProvider,
                    SourceProvider,
                    TestCasesProvider,
                    RunConfigProvider
                  >(
                    builder:
                        (context, judgeProvider, source, cases, config, child) {
                          return FilledButton.icon(
                            onPressed: judgeProvider.isRunning
                                ? () => judgeProvider.cancelAll()
                                : () {
                                    judgeProvider.startJudge(
                                      sourceProvider: source,
                                      casesProvider: cases,
                                      configProvider: config,
                                    );
                                  },
                            icon: Icon(
                              judgeProvider.isRunning
                                  ? Icons.stop_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            label: Text(
                              judgeProvider.isRunning
                                  ? "STOP JUDGE"
                                  : "RUN JUDGE",
                            ),
                          );
                        },
                  ),
                ],
              ),
            ),
          ),
          // 进度条
          const LinearProgressIndicator(value: 0.0),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return oldDelegate != this;
  }
}

// --- 通用组件：控制面板卡片 ---
class _ControlCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _ControlCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0, // 专业软件推荐扁平化
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant), // 细边框
      ),
      color: colorScheme.surface, // 保持与背景一致或稍微亮一点
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Icon(icon, size: 18, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Card Body
          Expanded(child: child),
        ],
      ),
    );
  }
}

// --- 源代码选择卡片 ---
class SourceSelectCard extends StatelessWidget {
  const SourceSelectCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Consumer<SourceProvider>(
      builder: (context, provider, _) {
        final hasFile = provider.hasFile;

        // 如果没有文件，显示点击上传样式
        if (!hasFile) {
          return InkWell(
            onTap: () => provider.pickFile(),
            child: Container(
              width: double.infinity,
              height: double.infinity, // 填满 Card
              color: colorScheme.surfaceContainerLowest, // 浅色背景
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
            ),
          );
        }

        // 如果有文件，显示文件信息
        return Container(
          color: colorScheme.surfaceContainerLowest,
          child: Stack(
            children: [
              // 居中显示文件名
              Center(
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
              ),

              // 右上角清除按钮
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filledTonal(
                  onPressed: () => provider.clear(),
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: "Clear file",
                ),
              ),

              // 右下角重新选择按钮
              Positioned(
                bottom: 8,
                right: 8,
                child: TextButton.icon(
                  onPressed: () => provider.pickFile(),
                  icon: const Icon(Icons.change_circle_outlined, size: 16),
                  label: const Text("Change"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// --- 测试用例选择卡片 ---
class TestCaseSelectCard extends StatelessWidget {
  const TestCaseSelectCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Consumer<TestCasesProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final pairedCount = provider.pairedCases.length;
        final orphanCount = provider.orphanCases.length;
        final hasCases = pairedCount > 0 || orphanCount > 0;

        return Column(
          children: [
            // 中间状态展示区
            Expanded(
              child: InkWell(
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
              ),
            ),

            // 底部操作栏
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              color: colorScheme.surfaceContainerHigh,
              child: Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () => provider.pickFiles(),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text("Add"),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                  if (hasCases) ...[
                    const VerticalDivider(width: 8, indent: 8, endIndent: 8),
                    IconButton(
                      onPressed: () => provider.clear(),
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
            ),
          ],
        );
      },
    );
  }
}
