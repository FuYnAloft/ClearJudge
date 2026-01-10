import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

bool get isDesktop =>
    Platform.isWindows || Platform.isLinux || Platform.isMacOS;
bool get isMobile => Platform.isAndroid || Platform.isIOS;

class AppShell extends StatelessWidget {
  final Widget navigator;
  const AppShell({super.key, required this.navigator});

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: navigator,
      );
    }

    const double titleBarHeight = 32.0;
    const double resizeEdgeSize = 4.0; // 这里的 4 像素是缩放感应区的宽度

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          // 1. 底层：内容区 (Navigator)
          Positioned.fill(
            child: Builder(
              builder: (context) {
                final mediaQuery = MediaQuery.of(context);
                final newMediaQuery = mediaQuery.copyWith(
                  padding: mediaQuery.padding.copyWith(top: titleBarHeight),
                );
                return MediaQuery(data: newMediaQuery, child: navigator);
              },
            ),
          ),
          // 2. 顶层：标题栏/拖动区/按钮
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: titleBarHeight,
            child: WindowButtonsOverlay(),
          ),

          // 3. 核心：顶部边缘缩放感应器 (手动触发原生缩放)
          // 所有东西
          Positioned(
            top: 0,
            left: resizeEdgeSize, // 避开左右角，如果你左右角已经能缩放了
            right: resizeEdgeSize,
            height: resizeEdgeSize,
            child: MouseRegion(
              cursor: SystemMouseCursors.resizeUp, // 强制显示“向上缩放”手势
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onPanStart: (_) async {
                  // 关键点：调用 window_manager 的原生 API
                  await windowManager.startResizing(ResizeEdge.top);
                },
              ),
            ),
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
