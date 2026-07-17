import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../models/user_model.dart';
import 'nav_items.dart';
import '../../theme/app_shadows.dart';

class AppBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;
  final UserRole role;

  const AppBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    final items = getNavItemsForRole(role);
    final safeAreaBottom = MediaQuery.paddingOf(context).bottom;

    final validIndex = selectedIndex < items.length ? selectedIndex : 0;

    if (selectedIndex != validIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onTap(0);
      });
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        boxShadow: AppShadows.softOf(context),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: context.colors.surfaceContainerLowest.withOpacity(0.8),
            padding: EdgeInsets.only(
              left: 4,
              right: 4,
              top: 8,
              bottom: safeAreaBottom > 0 ? safeAreaBottom : 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(items.length, (index) {
                final isSelected = validIndex == index;
                final item = items[index];

                return Flexible(
                  flex: 1,
                  child: isSelected
                      ? Container(
                          decoration: BoxDecoration(
                            color: context.colors.primaryContainer,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6, // Reduced from 10 to 6
                            vertical: 4, // Reduced from 6 to 4
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                item.activeIcon,
                                color: context.colors.onPrimaryContainer,
                                size: 14, // Reduced from 16 to 14
                              ),
                              const SizedBox(width: 2), // Reduced from 4 to 2
                              Flexible(
                                child: Text(
                                  item.label,
                                  style: AppTypography.labelMedium.copyWith(
                                    color: context.colors.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 9, // Reduced from 10 to 9
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        )
                      : GestureDetector(
                          onTap: () => onTap(index),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2,
                              vertical: 4,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  item.icon,
                                  color: context.colors.onSurfaceVariant,
                                  size: 18, // Reduced from 20 to 18
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.label,
                                  style: AppTypography.labelMedium.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                    fontSize: 8, // Reduced from 9 to 8
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ],
                            ),
                          ),
                        ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
