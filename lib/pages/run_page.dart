import 'package:clear_judge/widgets/expandable_card.dart';
import 'package:flutter/material.dart';
import 'package:waterfall_flow/waterfall_flow.dart';

class RunPage extends StatelessWidget {
  const RunPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      // 核心修改：使用 CustomScrollView 统一滚动
      body: CustomScrollView(
        slivers: [
          // 1. 头部区域 (输入框 + 按钮)
          // SliverToBoxAdapter 可以把任何普通 Widget 变成 Sliver
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.of(context).padding.top,
                16,
                16,
              ),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _TopInputSection(),
                  const SizedBox(height: 20),
                  const _SubmitButton(),
                  const SizedBox(height: 10), // 底部留一点白
                ],
              ),
            ),
          ),

          // 2. 粘性标题 (可选)
          // 如果你希望滚动时，“测试结果”这几个字吸附在顶部，可以用这个
          SliverPersistentHeader(
            pinned: true,
            delegate: _SectionHeaderDelegate("测试结果列表 (Results)"),
          ),

          // 3. 瀑布流区域
          // 这里的代码逻辑直接取自 Test1Page，但换成了 SliverWaterfallFlow
          const _ResultListSliver(),
        ],
      ),
    );
  }
}

// ------------------------------------------------------
// 组件：瀑布流 Sliver 版 (原 Test1Page 的逻辑)
// ------------------------------------------------------
class _ResultListSliver extends StatelessWidget {
  const _ResultListSliver();

  @override
  Widget build(BuildContext context) {
    // 模拟数据
    final List<Color> colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];

    return SliverPadding(
      padding: const EdgeInsets.all(12.0),
      sliver: SliverWaterfallFlow(
        gridDelegate: const SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.0,
          mainAxisSpacing: 12.0,
        ),
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) {
            final color = colors[index % colors.length];
            // 模拟高度
            final contentHeight = 100.0 + (index * 50) % 200;

            return ExpandableCard(
              isBreathing: index == 0, // 假装第一个正在运行
              titleBgColor: Colors.white,
              childBgColor: Color.alphaBlend(
                color.withValues(alpha: 0.1),
                Colors.white,
              ),
              borderRadius: 18.0,
              hasTitlePadding: false,
              hasChildPadding: false,
              title: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.2),
                      radius: 12,
                      child: Text(
                        "$index",
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Case #$index",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    // 假装显示时间
                    Text(
                      "${(index * 10)}ms",
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              child: Container(
                height: contentHeight,
                alignment: Alignment.center,
                child: Text(
                  "Output Diff...\nHeight: ${contentHeight.toInt()}",
                  textAlign: TextAlign.center,
                ),
              ),
            );
          },
          childCount: 20, // 列表长度
        ),
      ),
    );
  }
}

// ------------------------------------------------------
// 组件：粘性标题 Delegate (可选装饰)
// ------------------------------------------------------
class _SectionHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String title;
  _SectionHeaderDelegate(this.title);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: const Color(0xFFF5F5F7), // 与背景色一致
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey.shade600,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  @override
  double get maxExtent => 40;
  @override
  double get minExtent => 40;
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}

// ------------------------------------------------------
// 组件：顶部输入区 (响应式布局)
// ------------------------------------------------------
class _TopInputSection extends StatelessWidget {
  const _TopInputSection();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 阈值：宽度小于 900px 时切换为竖排
        bool isDesktop = constraints.maxWidth > 900;
        double boxHeight = 320; // 桌面端固定高度，保持整齐

        if (isDesktop) {
          return SizedBox(
            height: boxHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: _MockSourceChamber()), // 代码框宽一点
                const SizedBox(width: 16),
                Expanded(flex: 2, child: _MockDataHub()),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: _MockRunnerConfig()),
              ],
            ),
          );
        } else {
          // 移动端/窄屏：竖向堆叠
          return Column(
            children: [
              SizedBox(height: boxHeight, child: _MockSourceChamber()),
              const SizedBox(height: 16),
              SizedBox(height: 200, child: _MockDataHub()), // 窄屏下高度减小
              const SizedBox(height: 16),
              SizedBox(height: 250, child: _MockRunnerConfig()),
            ],
          );
        }
      },
    );
  }
}

// ------------------------------------------------------
// 组件：提交按钮
// ------------------------------------------------------
class _SubmitButton extends StatelessWidget {
  const _SubmitButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          // TODO: 触发判题逻辑
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6200EE), // 品牌主色 (Deep Purple)
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: const Color(0xFF6200EE).withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.play_arrow_rounded, size: 28),
            SizedBox(width: 8),
            Text(
              "提交评审 (Run Judge)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------
// Mock 组件：为了展示视觉效果的占位符
// ------------------------------------------------------

// 基础容器样式
class _PanelContainer extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget? headerAction;
  final Widget body;

  const _PanelContainer({
    required this.title,
    required this.icon,
    required this.body,
    this.headerAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E), // 模拟 VSCode 深色背景
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF2D2D2D), // 稍亮的头部
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (headerAction != null) headerAction!,
              ],
            ),
          ),
          // Body
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(12),
              ),
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

// 1. 源代码舱 Mock
class _MockSourceChamber extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _PanelContainer(
      title: "solution.cpp",
      icon: Icons.code,
      headerAction: Row(
        children: [
          _miniBtn("C++20"),
          const SizedBox(width: 4),
          const Icon(Icons.paste, size: 14, color: Colors.grey),
        ],
      ),
      body: Stack(
        children: [
          Container(color: const Color(0xFF1E1E1E)), // 编辑器背景
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.upload_file, size: 48, color: Colors.grey.shade700),
                const SizedBox(height: 12),
                Text(
                  "拖入代码文件\n或 Ctrl+V 粘贴",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
          // 模拟行号
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 30,
            child: Container(color: const Color(0xFF252526)),
          ),
        ],
      ),
    );
  }

  Widget _miniBtn(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.blue, fontSize: 10),
      ),
    );
  }
}

// 2. 数据中心 Mock
class _MockDataHub extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _PanelContainer(
      title: "Test Cases",
      icon: Icons.folder_zip,
      headerAction: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          "0 Pairs",
          style: TextStyle(color: Colors.orange, fontSize: 10),
        ),
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.grey.withValues(alpha: 0.2),
            width: 2,
          ),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(12),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.move_to_inbox, size: 32, color: Colors.grey.shade700),
            const SizedBox(height: 8),
            Text(
              "拖入 .in / .out",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// 3. 配置中心 Mock
class _MockRunnerConfig extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _PanelContainer(
      title: "Configuration",
      icon: Icons.tune,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _configRow(Icons.timer, "Time", "1000 ms"),
            const SizedBox(height: 16),
            _configRow(Icons.memory, "Memory", "256 MB"),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(8),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.grey.shade800),
              ),
              child: const Text(
                "-O2 -std=c++14",
                style: TextStyle(
                  color: Colors.grey,
                  fontFamily: 'monospace',
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _configRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 18),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
