import 'package:flutter/material.dart';

import 'package:clear_judge/models/judge_status.dart';

class CaseMonitorCard extends StatelessWidget {
  final int index; // 测试点编号 (#1, #2...)
  final JudgeStatus status;
  final Duration? timeUsed;
  final int? memoryUsedBytes;
  final String? errorMessage; // 用于 Tooltip 显示错误详情
  final VoidCallback? onTap; // 点击查看详情（如 Diff）
  final String? subtitle; // 小字

  const CaseMonitorCard({
    super.key,
    required this.index,
    required this.status,
    this.timeUsed,
    this.memoryUsedBytes,
    this.errorMessage,
    this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    // 1. 获取当前状态对应的视觉风格 (颜色、图标、文本)
    final style = _StatusAppearance.fromStatus(context, status);

    // 2. 格式化数据
    final timeStr = timeUsed != null ? "${timeUsed!.inMilliseconds}ms" : "--";
    final memStr = memoryUsedBytes != null
        ? "${(memoryUsedBytes! / 1024).toStringAsFixed(0)}KB"
        : "--";

    return Tooltip(
      message: errorMessage ?? style.label, // 鼠标悬停显示详细错误或状态
      waitDuration: const Duration(milliseconds: 500),
      child: Card(
        elevation: 0, // M3 推荐扁平化 + 边框
        margin: EdgeInsets.zero,
        // 使用 Tonal 背景色 (浅色背景 + 深色文字)
        color: style.backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: style.borderColor, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: style.primaryColor.withValues(alpha: 0.2),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // --- Top Row: ID & Icon ---
                Row(
                  children: [
                    // ID 使用等宽字体，体现专业感
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: style.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "#${index + 1}",
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          color: style.primaryColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // 状态图标
                    if (status == .running || status == .pending)
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: style.primaryColor,
                        ),
                      )
                    else
                      Icon(style.icon, size: 18, color: style.primaryColor),
                  ],
                ),

                // --- Middle: Status Label ---
                Expanded(
                  child: Column(
                    // 让文字组在中间区域垂直居中 (如果不需要居中，改用 MainAxisAlignment.start 并加 Padding)
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 主状态文字
                      Text(
                        style.label.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: style.primaryColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          letterSpacing: 0.5,
                          height: 1.1, // 稍微收紧行高
                        ),
                      ),
                      // 小字 (紧贴 Title)
                      (subtitle != null)
                          ? Padding(
                              padding: const EdgeInsets.only(
                                top: 2.0,
                              ), // 仅保留微小间距
                              child: Text(
                                subtitle!,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  height: 1.2,
                                  color: style.onSurfaceColor.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox(height: 12),
                    ],
                  ),
                ),

                // --- Bottom: Metrics ---
                // 只有成功或失败时才显示时间和内存
                if (status.isFinished)
                  Row(
                    children: [
                      _MetricItem(
                        icon: Icons.timer_outlined,
                        text: timeStr,
                        color: style.onSurfaceColor,
                      ),
                      const SizedBox(width: 10),
                      _MetricItem(
                        icon: Icons.memory,
                        text: memStr,
                        color: style.onSurfaceColor,
                      ),
                    ],
                  )
                else
                  // 运行时或等待时显示占位符或简略信息
                  Text(
                    status == .pending ? "Pending..." : "Running...",
                    style: TextStyle(
                      fontSize: 11,
                      color: style.onSurfaceColor.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- 辅助组件：显示具体的数值 ---
class _MetricItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _MetricItem({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color.withValues(alpha: 0.7)),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }
}

// --- 辅助类：状态到视觉风格的映射 ---
class _StatusAppearance {
  final Color primaryColor; // 主色 (图标、文字)
  final Color backgroundColor; // 背景色 (浅色)
  final Color borderColor; // 边框色
  final Color onSurfaceColor; // 辅助文本色
  final IconData icon;
  final String label;

  _StatusAppearance({
    required this.primaryColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.onSurfaceColor,
    required this.icon,
    required this.label,
  });

  factory _StatusAppearance.fromStatus(
    BuildContext context,
    JudgeStatus status,
  ) {
    final scheme = Theme.of(context).colorScheme;

    // 定义基础语义颜色
    // 成功 = Green, 错误 = Red, 警告/等待 = Grey/Orange, 运行 = Blue
    Color baseColor;
    IconData iconData;
    String labelText;

    switch (status) {
      case .accepted:
        baseColor = Colors.green.shade700; // AC 绿
        iconData = Icons.check_circle;
        labelText = "Accepted";
        break;

      case .wrongAnswer:
        baseColor = Colors.red.shade700; // WA 红
        iconData = Icons.cancel;
        labelText = "Wrong Answer";
        break;

      case .timeLimitExceeded:
        baseColor = Colors.orange.shade800; // TLE 橙
        iconData = Icons.timer_off;
        labelText = "Time Limit Exceeded";
        break;

      case .memoryLimitExceeded:
        baseColor = Colors.deepOrange.shade800;
        iconData = Icons.memory;
        labelText = "Memory Limit Exceeded";
        break;

      case .runtimeError:
        baseColor = Colors.purple.shade700; // RE 紫
        iconData = Icons.bug_report;
        labelText = "Runtime Error";
        break;

      case .compilationError:
        baseColor = Colors.blueGrey.shade700;
        iconData = Icons.build_circle;
        labelText = "Compilation Error";
        break;

      case .running:
        baseColor = scheme.primary;
        iconData = Icons.play_arrow; // 其实会被 CircularProgressIndicator 替代
        labelText = "Running";
        break;

      case .pending:
        baseColor = scheme.outline; // 灰色
        iconData = Icons.hourglass_empty;
        labelText = "Pending";
        break;

      case .internalError:
        baseColor = Colors.black87;
        iconData = Icons.error_outline;
        labelText = "System Error";
        break;

      case .canceled:
        baseColor = scheme.outline;
        iconData = Icons.cancel_outlined;
        labelText = "Canceled";

      case .unknown:
        baseColor = scheme.outline;
        iconData = Icons.help_outline;
        labelText = "Unknown";
    }

    // 生成 M3 风格的衍生色
    return _StatusAppearance(
      primaryColor: baseColor,
      // 背景色：非常浅的透明色，混入一点 Surface 颜色以防底色干扰
      backgroundColor: Color.alphaBlend(
        baseColor.withValues(alpha: 0.08),
        scheme.surface,
      ),
      // 边框色：稍微深一点，增加界限感
      borderColor: baseColor.withValues(alpha: 0.2),
      onSurfaceColor: scheme.onSurface,
      icon: iconData,
      label: labelText,
    );
  }
}
