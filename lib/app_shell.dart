import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

bool get isDesktop =>
    !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);
bool get isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

class AppShell extends StatelessWidget {
  final Widget navigator;

  const AppShell({super.key, required this.navigator});

  @override
  Widget build(BuildContext context) {
    // 1. Web 端
    if (kIsWeb) return navigator;

    // 2. Mobile 端
    if (isMobile) {
      return Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: navigator,
      );
    }

    // 3. Desktop 端 - 沉浸式布局
    const double titleBarHeight = 32.0; // 定义标题栏高度

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          // === 层级 0：应用内容 (Navigator) ===
          Positioned.fill(
            // 核心修改：这里使用 Builder 获取上下文，以便修改 MediaQuery
            child: Builder(
              builder: (context) {
                // 获取当前媒体查询数据
                final mediaQuery = MediaQuery.of(context);

                // 我们手动把 "padding.top" 设为标题栏高度
                // 这样 Flutter 内部所有组件都会认为顶部有一个 "系统刘海"
                final newMediaQuery = mediaQuery.copyWith(
                  padding: mediaQuery.padding.copyWith(top: titleBarHeight),
                );

                return MediaQuery(
                  data: newMediaQuery,
                  child: navigator, // 这里的页面现在知道顶部有“刘海”了
                );
              },
            ),
          ),

          // === 层级 1：窗口控制层 ===
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: titleBarHeight,
            child: WindowButtonsOverlay(),
          ),
        ],
      ),
    );
  }
}

class WindowButtonsOverlay extends StatelessWidget {
  const WindowButtonsOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        // 1. 拖拽区域 (占据剩余空间)
        // 这里的 DragToMoveArea 是透明的，用户看不到它，
        // 但可以通过按住页面顶部的空白区域来拖动窗口。
        Expanded(
          child: DragToMoveArea(
            child: Container(
              color: Colors.transparent, // 保持透明，让底下的 AppBar 颜色透出来
            ),
          ),
        ),

        // 2. 窗口控制按钮 (Windows/Linux)
        // 悬浮在右上角
        if (!Platform.isMacOS)
          SizedBox(
            width: 138, // 锁定宽度，防止布局错误
            child: WindowCaption(
              brightness: isDark ? Brightness.dark : Brightness.light,
              backgroundColor: Colors.transparent, // 背景透明
            ),
          ),

        // macOS: 按钮在左侧，已被原生处理。
        // 此处不需要占位，因为 Row 的前面是 Expanded，会自动把这里留空。
      ],
    );
  }
}
