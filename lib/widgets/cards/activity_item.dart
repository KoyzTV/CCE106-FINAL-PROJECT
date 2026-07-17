import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';

class ActivityItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String trailingAmount;
  final String timeAgo;
  final IconData icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;

  const ActivityItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.trailingAmount,
    required this.timeAgo,
    required this.icon,
    this.iconColor,
    this.iconBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = iconColor ?? context.colors.primary;
    final accentBackground = iconBackgroundColor ?? accent.withOpacity(0.12);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accentBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.labelMedium.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                trailingAmount,
                style: AppTypography.bodyMedium.copyWith(
                  color: context.colors.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                timeAgo,
                style: AppTypography.labelMedium.copyWith(
                  color: context.colors.outline,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
