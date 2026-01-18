import 'package:flutter/material.dart';

import 'package:clear_judge/models/judge_status.dart';
import 'package:clear_judge/themes/judge_result_colors.dart';

class CaseMonitorCard extends StatelessWidget {
  final String name; // 测试点编号 (#1, #2...)
  final JudgeStatus status;
  final Duration? timeUsed;
  final int? memoryUsedBytes;
  final String? errorMessage; // 用于 Tooltip 显示错误详情
  final VoidCallback? onTap; // 点击查看详情（如 Diff）
  final String? subtitle; // 小字

  const CaseMonitorCard({
    super.key,
    required this.name,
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
        elevation: 0,
        // M3 推荐扁平化 + 边框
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
                        "#$name",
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
                      // 占位平衡
                      SizedBox(height: 8),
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
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0), // 仅保留微小间距
                        child: Text(
                          subtitle ?? ' ',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.2,
                            color: style.onSurfaceColor.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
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
        Icon(icon, size: 16, color: color.withValues(alpha: 0.7)),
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

  /// 模拟 MaterialColor 的 shade 效果
  /// [color] 原始颜色（相当于 shade500）
  /// [shade] 目标 shade 等级，范围 0~1，如 0.7 表示 shade700，0.8 表示 shade800
  /// Material shade 通过调整 HSL 亮度实现
  static Color _shade(Color color, double shade) {
    assert(shade >= 0 && shade <= 1, 'shade must be between 0 and 1');
    final hsl = HSLColor.fromColor(color);
    // shade 越大，亮度越低
    final factor =
        1.0 -
        (shade - 0.5); // shade500 -> 1.0, shade700 -> 0.8, shade800 -> 0.7
    return hsl
        .withLightness((hsl.lightness * factor).clamp(0.0, 1.0))
        .toColor();
  }

  factory _StatusAppearance.fromStatus(
    BuildContext context,
    JudgeStatus status,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final judgeColors = Theme.of(context).extension<JudgeResultColors>()!;

    // 定义基础语义颜色
    Color baseColor;
    IconData iconData;
    String labelText;

    switch (status) {
      case .accepted:
        baseColor = _shade(judgeColors.accepted, 0.7);
        iconData = Icons.check_circle;
        labelText = "Accepted";
        break;

      case .wrongAnswer:
        baseColor = _shade(judgeColors.wrongAnswer, 0.7);
        iconData = Icons.cancel;
        labelText = "Wrong Answer";
        break;

      case .timeLimitExceeded:
        baseColor = _shade(judgeColors.timeLimitExceeded, 0.65);
        iconData = Icons.timer_off;
        labelText = "Time Limit Exceeded";
        break;

      case .memoryLimitExceeded:
        baseColor = _shade(judgeColors.memoryLimitExceeded, 0.8);
        iconData = Icons.memory;
        labelText = "Memory Limit Exceeded";
        break;

      case .runtimeError:
        baseColor = _shade(judgeColors.runtimeError, 0.7);
        iconData = Icons.bug_report;
        labelText = "Runtime Error";
        break;

      case .compilationError:
        baseColor = _shade(judgeColors.compilationError, 0.7);
        iconData = Icons.build_circle;
        labelText = "Compilation Error";
        break;

      case .running:
        baseColor = _shade(judgeColors.running, 0.7);
        iconData = Icons.play_arrow;
        labelText = "Running";
        break;

      case .pending:
        baseColor = scheme.outline; // 保留动态主题色
        iconData = Icons.hourglass_empty;
        labelText = "Pending";
        break;

      case .internalError:
        baseColor = judgeColors.internalError.withValues(
          alpha: 0.87,
        ); // black87
        iconData = Icons.error_outline;
        labelText = "System Error";
        break;

      case .canceled:
        baseColor = scheme.outline; // 保留动态主题色
        iconData = Icons.cancel_outlined;
        labelText = "Canceled";

      case .unknown:
        baseColor = scheme.outline; // 保留动态主题色
        iconData = Icons.help_outline;
        labelText = "Unknown";
    }

    // 生成 M3 风格的衍生色
    return _StatusAppearance(
      primaryColor: baseColor,
      backgroundColor: Color.alphaBlend(
        baseColor.withValues(alpha: 0.08),
        scheme.surface,
      ),
      borderColor: baseColor.withValues(alpha: 0.2),
      onSurfaceColor: scheme.onSurface,
      icon: iconData,
      label: labelText,
    );
  }
}
