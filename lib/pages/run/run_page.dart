import 'package:flutter/material.dart';
import 'widgets/action_bar_elements.dart';
import 'widgets/result_matrix.dart';
import 'widgets/run_config_card.dart';
import 'widgets/source_code_card.dart';
import 'widgets/test_cases_card.dart';

// === 主运行页面 (改为 StatefulWidget 以监听滚动) ===
class RunPage extends StatefulWidget {
  const RunPage({super.key});

  @override
  State<RunPage> createState() => _RunPageState();
}

class _RunPageState extends State<RunPage> {
  late ScrollController _scrollController;

  // 控制安全区背景是否变色
  bool _isSafeAreaColored = false;

  // Deck (配置区) 的高度，需要与布局中的高度保持一致
  static const double _deckHeight = 400.0;

  // action bar 进入状态栏的高度
  static const double _immersionHeight = 8;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // 当滚动距离超过 Deck 高度时，Action Bar 正好吸附在安全区下方
    // 此时安全区占位符变为不透明
    final shouldBeColored =
        _scrollController.offset >= _deckHeight + _immersionHeight;

    if (_isSafeAreaColored != shouldBeColored) {
      setState(() {
        _isSafeAreaColored = shouldBeColored;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      // 沉浸式状态栏：设置状态栏本身透明，字体颜色自适应
      extendBodyBehindAppBar: true,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // === 1. 安全区占位 Header (Pinned) ===
          // 它始终吸在顶部。初始透明，Deck可以滚到它后面。
          // 当Action Bar撞上它时，它变色。
          SliverPersistentHeader(
            pinned: true,
            delegate: _SafeAreaHeaderDelegate(
              height: topPadding - _immersionHeight,
              color: _isSafeAreaColored
                  ? colorScheme.surface
                  : colorScheme.surface.withValues(alpha: 0),
            ),
          ),
          // 补充一个高度为 immersionHeight 的空白 Sliver
          SliverToBoxAdapter(child: SizedBox(height: _immersionHeight)),

          // === 2. Top Control Deck (输入与配置区) ===
          // 初始状态下，SliverPersistentHeader 会把这个 Deck 往下推 topPadding 的距离
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              height: _deckHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 3, child: SourceCodeCard()),
                  const SizedBox(width: 16),
                  Expanded(flex: 3, child: TestCasesCard()),
                  const SizedBox(width: 16),
                  Expanded(flex: 4, child: RunConfigCard()),
                ],
              ),
            ),
          ),

          // === 3. Action Bar (操作条) ===
          // 当它滚动上来时，会停在第一个 Pinned Header (安全区) 的下方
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

// === 新增：安全区占位委托 ===
class _SafeAreaHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double height;
  final Color color;

  _SafeAreaHeaderDelegate({required this.height, required this.color});

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // 这是一个简单的变色容器
    return AnimatedContainer(
      color: color,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      height: height,
      width: .infinity,
    );
  }

  @override
  bool shouldRebuild(covariant _SafeAreaHeaderDelegate oldDelegate) {
    // 当颜色或高度变化时重建
    return oldDelegate.color != color || oldDelegate.height != height;
  }
}

// === 原有：ActionBar吸顶委托 (保持逻辑不变) ===
class _ActionBarDelegate extends SliverPersistentHeaderDelegate {
  final ColorScheme colorScheme;

  const _ActionBarDelegate({required this.colorScheme});

  @override
  double get minExtent => 80.0;

  @override
  double get maxExtent => 80.0;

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
                  color: Colors.black.withValues(alpha: 0.15),
                  offset: const Offset(0, 4),
                  blurRadius: 12,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: [
                  SummaryText(),
                  const Spacer(),
                  ClearButton(),
                  const SizedBox(width: 12),
                  RunButton(),
                ],
              ),
            ),
          ),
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
