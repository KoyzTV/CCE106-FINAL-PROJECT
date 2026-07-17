import 'package:flutter/material.dart';

import 'app_button.dart';

/// Full-width primary action button.
///
/// Kept as a named wrapper because several screens depend on this API; the
/// styling itself is delegated to [AppButton] so there is one implementation.
class AppPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;
  final IconData? iconData;

  const AppPrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.height = 56,
    this.iconData,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: text,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: iconData,
      size: height >= 56 ? AppButtonSize.large : AppButtonSize.medium,
      fullWidth: true,
    );
  }
}
