import 'package:flutter/material.dart';

class CustomErrorWidget extends StatelessWidget {
  final String errorMessage;

  const CustomErrorWidget({super.key, required this.errorMessage});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.grey[500],
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 1. 获取当前 Widget 可用的最大高度和宽度
          final double maxHeight = constraints.maxHeight;
          final double maxWidth = constraints.maxWidth;

          // 2. 设置一个阈值：如果高度小于 250 像素，则判定为“空间过小”，隐藏文字
          final bool showText = maxHeight > 250;

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // --- 图片部分 ---
                  Flexible(
                    flex: 3,
                    child: Image.asset(
                      'assets/images/baka.png',
                      // BoxFit.contain 确保图片完整显示，不会超出边界，也不会被裁剪
                      fit: BoxFit.contain,
                      width: maxWidth * 0.8, // 限制宽度最高为容器的 80%
                    ),
                  ),

                  // --- 文字部分（条件渲染） ---
                  if (showText) ...[
                    const SizedBox(height: 16),
                    const Text(
                      "Something went wrong...",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // 使用 Flexible + SingleChildScrollView 防止文字太长导致二次溢出
                    Flexible(
                      flex: 2,
                      child: SingleChildScrollView(
                        child: SelectableText(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.red[400],
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
