import 'package:flutter/material.dart';

import 'app_button.dart';

/// Full-width outlined action button. Styling is delegated to [AppButton].
class AppSecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double height;
  final IconData? iconData;

  const AppSecondaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.height = 56,
    this.iconData,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton.outlined(
      label: text,
      onPressed: onPressed,
      icon: iconData,
      size: height >= 56 ? AppButtonSize.large : AppButtonSize.medium,
      fullWidth: true,
    );
  }
}
