import 'package:flutter/material.dart';

import 'widgets/action_bar_elements.dart';
import 'widgets/result_matrix.dart';
import 'widgets/run_config_card.dart';
import 'widgets/source_code_card.dart';
import 'widgets/test_cases_card.dart';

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
    final isSticky = shrinkOffset > 0;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: isSticky
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  offset: const Offset(0, 4),
                  blurRadius: 12,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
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
