import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../theme/app_shadows.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  /// Both default to the theme's primary tone when omitted.
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final bool isPrimaryStyle;
  final Widget? trendWidget;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.isPrimaryStyle = false,
    this.trendWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (isPrimaryStyle) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 180;

          return Container(
            constraints: const BoxConstraints(minHeight: 120),
            padding: EdgeInsets.all(isCompact ? 12 : 16),
            decoration: BoxDecoration(
              color: context.colors.primary,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppShadows.mediumOf(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: isCompact ? 28 : 32,
                      height: isCompact ? 28 : 32,
                      decoration: BoxDecoration(
                        color: context.colors.onPrimary.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        color: context.colors.onPrimary,
                        size: isCompact ? 16 : 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMedium.copyWith(
                          color: context.colors.primaryFixedDim,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headlineMediumMobile.copyWith(
                        color: context.colors.onPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: isCompact ? 18 : null,
                      ),
                    ),
                    if (trendWidget != null) trendWidget!,
                  ],
                ),
              ],
            ),
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 180;

        return Container(
          constraints: const BoxConstraints(minHeight: 120),
          padding: EdgeInsets.all(isCompact ? 12 : 16),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.colors.outlineVariant.withOpacity(0.3),
              width: 1,
            ),
            boxShadow: AppShadows.softOf(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Builder(builder: (context) {
                    final accent = iconColor ?? context.colors.primary;
                    return Container(
                      width: isCompact ? 28 : 32,
                      height: isCompact ? 28 : 32,
                      decoration: BoxDecoration(
                        color: iconBackgroundColor ?? accent.withOpacity(0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        color: accent,
                        size: isCompact ? 16 : 18,
                      ),
                    );
                  }),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMedium.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headlineMediumMobile.copyWith(
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: isCompact ? 18 : null,
                    ),
                  ),
                  if (trendWidget != null) trendWidget!,
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class StatCardTrend extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;

  const StatCardTrend({
    super.key,
    required this.text,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTypography.labelMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
