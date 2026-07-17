import 'package:flutter/material.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';

class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool bordered;

  final bool elevated;

  final Color? color;
  final double radius;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.bordered = true,
    this.elevated = false,
    this.color,
    this.radius = AppRadius.card,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _hovered = false;

  bool get _interactive => widget.onTap != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final brightness = theme.brightness;
    final borderRadius = BorderRadius.circular(widget.radius);

    final shadows = _hovered && _interactive
        ? AppShadows.medium(brightness)
        : widget.elevated
            ? AppShadows.medium(brightness)
            : AppShadows.soft(brightness);

    final card = AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.standard,
      decoration: BoxDecoration(
        color: widget.color ?? cs.surfaceContainerLowest,
        borderRadius: borderRadius,
        border: widget.bordered
            ? Border.all(
                color: _hovered && _interactive
                    ? cs.primary.withOpacity(0.35)
                    : cs.outlineVariant.withOpacity(0.5),
              )
            : null,
        boxShadow: shadows,
      ),
      child: Padding(
        padding: widget.padding ?? const EdgeInsets.all(AppSpacing.md),
        child: widget.child,
      ),
    );

    if (!_interactive) return card;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: borderRadius,
          child: card,
        ),
      ),
    );
  }
}
