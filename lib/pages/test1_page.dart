import 'dart:math';

import 'package:clear_judge/widgets/expandable_card.dart';
import 'package:flutter/material.dart';
import 'package:waterfall_flow/waterfall_flow.dart';

class Test1Page extends StatelessWidget {
  const Test1Page({super.key});

  @override
  Widget build(BuildContext context) {
    return WaterfallDemoPage();
  }
}

class WaterfallDemoPage extends StatelessWidget {
  const WaterfallDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 模拟一些数据
    final List<Color> colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];
    final Random random = Random();

    return Scaffold(
      backgroundColor: Colors.transparent,
      // appBar: AppBar(
      //   title: const Text("Expandable Waterfall"),
      //   backgroundColor: Colors.transparent,
      //   surfaceTintColor: Theme.of(context).colorScheme.primaryContainer,
      //   shadowColor: Theme.of(context).colorScheme.primaryContainer,
      //   scrolledUnderElevation: 0.2,
      // ),
      body: WaterfallFlow.builder(
        padding: EdgeInsets.fromLTRB(
          12.0,
          MediaQuery.of(context).padding.top,
          12.0,
          12.0,
        ),

        // 核心配置：SliverWaterfallFlowDelegateWithFixedCrossAxisCount
        gridDelegate: const SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // 列数
          crossAxisSpacing: 12.0, // 水平间距
          mainAxisSpacing: 12.0, // 垂直间距
        ),

        itemCount: 20,
        itemBuilder: (BuildContext context, int index) {
          // 随机生成一些不同高度的内容，模拟真实场景
          final contentHeight = 100.0 + random.nextInt(200);
          final color = colors[index % colors.length];

          return ExpandableCard(
            isBreathing: true,
            titleBgColor: Colors.white,
            childBgColor: .alphaBlend(
              color.withValues(alpha: 0.1),
              Colors.white,
            ),
            borderRadius: 18.0,
            hasTitlePadding: false,
            hasChildPadding: false,
            title: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.2),
                        child: Text("$index"),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Item $index",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        size: 20,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
                const LinearProgressIndicator(
                  value: null,
                  // 进度值 (0.0-1.0)，null 表示不确定进度
                  backgroundColor: Colors.grey,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                  minHeight: 4.0,
                  borderRadius: .all(.circular(4.0)),
                ),
              ],
            ),
            child: Container(
              height: contentHeight,
              // 模拟不同高度的内容
              padding: const EdgeInsets.all(8),
              alignment: Alignment.center,
              child: Text(
                "这里是隐藏的内容区域\n高度: ${contentHeight.toInt()}",
                textAlign: TextAlign.center,
                style: TextStyle(color: color.withValues(alpha: 0.8)),
              ),
            ),
          );
        },
      ),
    );
  }
}
