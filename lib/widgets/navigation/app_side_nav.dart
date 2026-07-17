import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../models/user_model.dart';
import '../common/role_badge.dart';
import 'nav_items.dart';
import '../common/user_avatar.dart';
import '../../theme/app_shadows.dart';

class AppSideNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;
  final UserModel user;

  const AppSideNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    final items = getNavItemsForRole(user.role);

    return Container(
      width: 256,
      height: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        border: Border(
          right: BorderSide(
            color: context.colors.outlineVariant.withOpacity(0.3),
            width: 1,
          ),
        ),
        boxShadow: AppShadows.softOf(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Logo
          Padding(
            padding:
                const EdgeInsets.only(left: 24, right: 24, top: 32, bottom: 24),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.colors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.storefront,
                    color: context.colors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'MarketManager',
                  style: AppTypography.headlineSmall.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),

          // User Profile Info
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                UserAvatar(
                  imageUrl: user.profileImageUrl,
                  name: user.name,
                  radius: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: AppTypography.titleLarge.copyWith(
                          color: context.colors.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      RoleBadge(role: user.role),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),

          // Navigation Links
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = selectedIndex == index;

                return GestureDetector(
                  onTap: () => onTap(index),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? context.colors.primaryContainer
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? item.activeIcon : item.icon,
                          color: isSelected
                              ? context.colors.onPrimaryContainer
                              : context.colors.onSurfaceVariant,
                          size: 22,
                        ),
                        const SizedBox(width: 16),
                        Text(
                          item.label,
                          style: AppTypography.bodyLarge.copyWith(
                            color: isSelected
                                ? context.colors.onPrimaryContainer
                                : context.colors.onSurfaceVariant,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
