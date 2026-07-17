import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_motion.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final mode = themeProvider.themeMode;

    final (icon, tooltip) = switch (mode) {
      ThemeMode.light => (Icons.light_mode_outlined, 'Light theme'),
      ThemeMode.dark => (Icons.dark_mode_outlined, 'Dark theme'),
      ThemeMode.system => (Icons.brightness_auto_outlined, 'System theme'),
    };

    return IconButton(
      tooltip: '$tooltip — tap to change',
      onPressed: themeProvider.toggle,
      icon: AnimatedSwitcher(
        duration: AppMotion.normal,
        switchInCurve: AppMotion.enter,
        switchOutCurve: AppMotion.exit,
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween<double>(begin: 0.75, end: 1).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: Icon(icon, key: ValueKey(mode)),
      ),
    );
  }
}
