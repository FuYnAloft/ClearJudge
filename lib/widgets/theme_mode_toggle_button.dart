import 'package:clear_judge/providers/theme_mode_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ThemeModeToggleButton extends StatelessWidget {
  const ThemeModeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<ThemeModeController>();
    final mode = context.select<ThemeModeController, ThemeMode>((c) => c.mode);

    final (icon, tooltip) = switch (mode) {
      ThemeMode.system => (Icons.brightness_auto, 'System theme'),
      ThemeMode.light => (Icons.light_mode, 'Light theme'),
      ThemeMode.dark => (Icons.dark_mode, 'Dark theme'),
    };

    const borderRadius = 12.0;

    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 56,
        height: 56,
        child: Material(
          color: Theme.of(context).colorScheme.primaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          elevation: 0, // 明确不要 elevation
          child: InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            onTap: controller.nextMode,
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}
