import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../models/user_model.dart';
import '../common/theme_toggle_button.dart';
import '../common/user_avatar.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final UserModel user;
  final VoidCallback? onNotificationPressed;

  const AppTopBar({
    super.key,
    required this.user,
    this.onNotificationPressed,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    String greeting = 'Good Morning';
    if (now.hour >= 12 && now.hour < 17) {
      greeting = 'Good Afternoon';
    } else if (now.hour >= 17) {
      greeting = 'Good Evening';
    }

    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      color: context.colors.background,
      padding: EdgeInsets.only(
        top: topPadding + 12,
        bottom: 12,
        left: 16,
        right: 16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
              UserAvatar(
                imageUrl: user.profileImageUrl,
                name: user.name,
                radius: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$greeting, ${user.name.split(' ')[0]}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headlineSmallMobile.copyWith(
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (user.role == UserRole.admin) ...[
                        Icon(
                          Icons.verified_user,
                          color: context.colors.primary,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Admin',
                          style: AppTypography.labelMedium.copyWith(
                            color: context.colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ] else if (user.role == UserRole.manager) ...[
                        Text(
                          'Manager',
                          style: AppTypography.labelMedium.copyWith(
                            color: context.colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ] else ...[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: context.colors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Cashier Active',
                          style: AppTypography.labelMedium.copyWith(
                            color: context.colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
              ],
            ),
          ),
          const ThemeToggleButton(),
          IconButton(
            onPressed: onNotificationPressed,
            tooltip: 'Notifications',
            icon: Stack(
              children: [
                Icon(
                  Icons.notifications_none,
                  color: context.colors.onSurfaceVariant,
                  size: 24,
                ),
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: context.colors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(80);
}
class AppDesktopTopBar extends StatelessWidget implements PreferredSizeWidget {
  final UserModel user;
  final String title;

  const AppDesktopTopBar({
    super.key,
    required this.user,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.colors.background,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.displayLarge.copyWith(
                  color: context.colors.onSurface,
                  fontSize: 28,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Real-time store performance metrics.',
                style: AppTypography.bodyMedium.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: context.colors.outlineVariant),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 16, color: context.colors.onSurface),
                    const SizedBox(width: 8),
                    Text('Today', style: AppTypography.labelMedium.copyWith(color: context.colors.onSurface)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const ThemeToggleButton(),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(70);
}

