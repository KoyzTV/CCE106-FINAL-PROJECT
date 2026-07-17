import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, outlined, text, danger, success }

enum AppButtonSize { small, medium, large }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  }) : variant = AppButtonVariant.text;

  const AppButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  }) : variant = AppButtonVariant.danger;

  const AppButton.success({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  }) : variant = AppButtonVariant.success;

  double get _height => switch (size) {
        AppButtonSize.small => 40,
        AppButtonSize.medium => 48,
        AppButtonSize.large => 56,
      };

  double get _iconSize => size == AppButtonSize.small ? 16 : 18;

  EdgeInsets get _padding => switch (size) {
        AppButtonSize.small =>
          const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        AppButtonSize.medium =>
          const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        AppButtonSize.large =>
          const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final enabled = onPressed != null && !isLoading;

    final child = _buildChild(context);

    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
          onPressed: enabled ? onPressed : null,
          style: _style(cs.primary, cs.onPrimary),
          child: child,
        ),
      AppButtonVariant.secondary => FilledButton(
          onPressed: enabled ? onPressed : null,
          style: _style(cs.secondaryContainer, cs.onSecondaryContainer),
          child: child,
        ),
      AppButtonVariant.danger => FilledButton(
          onPressed: enabled ? onPressed : null,
          style: _style(cs.error, cs.onError),
          child: child,
        ),
      AppButtonVariant.success => FilledButton(
          onPressed: enabled ? onPressed : null,
          style: _style(context.colors.success, context.colors.onSuccess),
          child: child,
        ),
      AppButtonVariant.outlined => OutlinedButton(
          onPressed: enabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: cs.primary,
            minimumSize: Size(0, _height),
            padding: _padding,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.buttonRadius,
            ),
          ),
          child: child,
        ),
      AppButtonVariant.text => TextButton(
          onPressed: enabled ? onPressed : null,
          style: TextButton.styleFrom(
            foregroundColor: cs.primary,
            minimumSize: Size(0, _height),
            padding: _padding,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.buttonRadius,
            ),
          ),
          child: child,
        ),
    };

    if (!fullWidth) return button;
    return SizedBox(width: double.infinity, child: button);
  }

  ButtonStyle _style(Color background, Color foreground) {
    return FilledButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
      minimumSize: Size(0, _height),
      padding: _padding,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.buttonRadius,
      ),
    );
  }

  Widget _buildChild(BuildContext context) {
    if (isLoading) {
      final indicatorColor = switch (variant) {
        AppButtonVariant.outlined ||
        AppButtonVariant.text =>
          Theme.of(context).colorScheme.primary,
        _ => Theme.of(context).colorScheme.onPrimary,
      };

      return SizedBox(
        height: _iconSize,
        width: _iconSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(indicatorColor),
        ),
      );
    }

    if (icon == null) return Text(label);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: _iconSize),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
