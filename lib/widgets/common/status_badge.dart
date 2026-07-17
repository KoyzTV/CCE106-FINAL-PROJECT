import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_typography.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final bool isSuccess;
  final bool isWarning;
  final bool isError;

  const StatusBadge({
    super.key,
    required this.label,
    this.isSuccess = false,
    this.isWarning = false,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final Color color;
    if (isSuccess) {
      color = colors.success;
    } else if (isWarning) {
      color = colors.warning;
    } else if (isError) {
      color = colors.error;
    } else {
      color = colors.outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withOpacity(0.32)),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
