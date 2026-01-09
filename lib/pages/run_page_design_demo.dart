import 'package:flutter/material.dart';

class RunPageDesignDemo extends StatelessWidget {
  const RunPageDesignDemo({super.key});

  @override
  Widget build(BuildContext context) {
    // 获取当前的主色调，用于后续配色
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface, // M3 基础背景
      body: Column(
        children: [
          // === 1. Top Control Deck (输入与配置区) ===
          // 使用 Expanded 限制高度，或者放入 SingleChildScrollView 防止溢出
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            height: 320, // 桌面端固定高度，显得整齐
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1.1 Source Code (占 3 份宽)
                Expanded(
                  flex: 3,
                  child: _ControlCard(
                    title: 'Source Code',
                    icon: Icons.code,
                    // 模拟已选择文件状态
                    child: _SourceCodePlaceholder(colorScheme: colorScheme),
                  ),
                ),
                const SizedBox(width: 12),
                // 1.2 Test Cases (占 2 份宽)
                Expanded(
                  flex: 2,
                  child: _ControlCard(
                    title: 'Test Data',
                    icon: Icons.folder_zip_outlined,
                    child: _TestCasePlaceholder(colorScheme: colorScheme),
                  ),
                ),
                const SizedBox(width: 12),
                // 1.3 Configuration (占 2 份宽)
                Expanded(
                  flex: 2,
                  child: _ControlCard(
                    title: 'Runner Config',
                    icon: Icons.tune,
                    child: _ConfigPlaceholder(colorScheme: colorScheme),
                  ),
                ),
              ],
            ),
          ),

          // === 2. Action Bar (操作条) ===
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                // 状态文本
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Ready to judge",
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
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
                // 运行按钮 - M3 Extended FAB 风格
                FilledButton.icon(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    elevation: 2, // 微微浮起
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text(
                    "RUN JUDGE",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 进度条 (可选，运行时显示)
          const LinearProgressIndicator(value: 0.0),

          // === 3. Result Matrix (结果区) ===
          Expanded(
            child: Container(
              color: colorScheme.surfaceContainer, // 稍微深一点的背景区分区域
              child: const _ResultGridMock(),
            ),
          ),
        ],
      ),
    );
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

// --- 占位组件：源代码 ---
class _SourceCodePlaceholder extends StatelessWidget {
  final ColorScheme colorScheme;
  const _SourceCodePlaceholder({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    // 模拟有文件被选中的状态
    return Stack(
      children: [
        // 代码预览背景
        Container(
          width: double.infinity,
          color: colorScheme.surfaceContainerLowest,
          padding: const EdgeInsets.all(12),
          child: Text(
            "#include <iostream>\nusing namespace std;\n\nint main() {\n  int a, b;\n  cin >> a >> b;\n  cout << a + b << endl;\n  return 0;\n}",
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              color: colorScheme.onSurface,
              height: 1.5,
            ),
          ),
        ),
        // 浮动的文件名标签
        Positioned(
          bottom: 12,
          right: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.description,
                  size: 14,
                  color: colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 4),
                Text(
                  "solution.cpp",
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// --- 占位组件：测试用例 ---
class _TestCasePlaceholder extends StatelessWidget {
  final ColorScheme colorScheme;
  const _TestCasePlaceholder({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 48,
                  color: colorScheme.primary.withOpacity(0.5),
                ),
                const SizedBox(height: 8),
                Text(
                  "20 Pairs Matched",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text("0 Orphans", style: TextStyle(color: colorScheme.outline)),
              ],
            ),
          ),
        ),
        // 底部操作栏
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          color: colorScheme.surfaceContainerHigh,
          child: TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_circle_outline, size: 18),
            label: const Text("Manage Cases"),
            style: TextButton.styleFrom(minimumSize: const Size(0, 36)),
          ),
        ),
      ],
    );
  }
}

// --- 占位组件：配置 ---
class _ConfigPlaceholder extends StatelessWidget {
  final ColorScheme colorScheme;
  const _ConfigPlaceholder({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _buildSlider(context, "Time Limit", "1000 ms", 0.3),
        const SizedBox(height: 16),
        _buildSlider(context, "Memory Limit", "256 MB", 0.5),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildChip(context, "C++20", true),
            _buildChip(context, "-O2", true),
            _buildChip(context, "Remote", false),
          ],
        ),
      ],
    );
  }

  Widget _buildSlider(
    BuildContext context,
    String label,
    String value,
    double percent,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(
              value,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(
          height: 24,
          child: Slider(
            value: percent,
            onChanged: (v) {},
            activeColor: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildChip(BuildContext context, String label, bool selected) {
    return FilterChip(
      selected: selected,
      label: Text(label),
      onSelected: (v) {},
      visualDensity: VisualDensity.compact,
      labelStyle: const TextStyle(fontSize: 11),
    );
  }
}

// --- 结果列表 ---
class _ResultGridMock extends StatelessWidget {
  const _ResultGridMock();

  @override
  Widget build(BuildContext context) {
    // 模拟 GridView
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200, // 限制卡片最大宽度
        childAspectRatio: 1.3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 20,
      itemBuilder: (context, index) {
        // 模拟几种状态
        final status = index == 0 ? "Running" : (index % 3 == 0 ? "WA" : "AC");
        Color color;
        IconData icon;

        if (status == "Running") {
          color = Colors.blue;
          icon = Icons.hourglass_empty;
        } else if (status == "WA") {
          color = Colors.red;
          icon = Icons.close;
        } else {
          color = Colors.green;
          icon = Icons.check;
        }

        final colorScheme = Theme.of(context).colorScheme;

        return Card(
          elevation: 0,
          color: color.withOpacity(0.1), // 浅色背景
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: color.withOpacity(0.3), width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "#${index + 1}",
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    if (status == "Running")
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      Icon(icon, size: 16, color: color),
                  ],
                ),
                const Spacer(),
                Text(
                  status == "Running"
                      ? "Running..."
                      : (status == "WA" ? "Wrong Answer" : "Accepted"),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "12ms / 256KB",
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
