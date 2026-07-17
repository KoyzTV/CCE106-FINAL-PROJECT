import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../models/user_model.dart';
import 'nav_items.dart';
import '../common/user_avatar.dart';

class AppNavRail extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;
  final UserModel user;

  const AppNavRail({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    final items = getNavItemsForRole(user.role);

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        border: Border(
          right: BorderSide(
            color: context.colors.outlineVariant.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: onTap,
        labelType: NavigationRailLabelType.all,
        backgroundColor: Colors.transparent,
        useIndicator: true,
        indicatorColor: context.colors.primaryContainer,
        selectedIconTheme: IconThemeData(color: context.colors.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: context.colors.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(color: context.colors.primary, fontWeight: FontWeight.w600),
        unselectedLabelTextStyle: TextStyle(color: context.colors.onSurfaceVariant),
        leading: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.colors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.storefront, color: context.colors.primary, size: 22),
          ),
        ),
        trailing: Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: UserAvatar(
                imageUrl: user.profileImageUrl,
                name: user.name,
                radius: 18,
              ),
            ),
          ),
        ),
        destinations: [
          for (final item in items)
            NavigationRailDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.activeIcon),
              label: Text(item.label),
            ),
        ],
      ),
    );
  }
}
