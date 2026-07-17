// lib/widgets/navigation/nav_items.dart
import 'package:flutter/material.dart';
import '../../models/user_model.dart';

class NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

List<NavItem> getNavItemsForRole(UserRole role) {
  switch (role) {
    case UserRole.admin:
      return const [
        NavItem(
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard),
        NavItem(
            label: 'Products',
            icon: Icons.inventory_2_outlined,
            activeIcon: Icons.inventory_2),
        NavItem(
            label: 'Reports',
            icon: Icons.analytics_outlined,
            activeIcon: Icons.analytics),
        NavItem(
            label: 'Users',
            icon: Icons.people_outline,
            activeIcon: Icons.people),
        NavItem(
            label: 'Profile',
            icon: Icons.person_outline,
            activeIcon: Icons.person),
      ];
    case UserRole.manager:
      return const [
        NavItem(
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard),
        NavItem(
            label: 'Products',
            icon: Icons.inventory_2_outlined,
            activeIcon: Icons.inventory_2),
        NavItem(
            label: 'Reports',
            icon: Icons.analytics_outlined,
            activeIcon: Icons.analytics),
        NavItem(
            label: 'Profile',
            icon: Icons.person_outline,
            activeIcon: Icons.person),
      ];
    case UserRole.cashier:
      return const [
        NavItem(
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard),
        NavItem(
            label: 'POS',
            icon: Icons.point_of_sale_outlined,
            activeIcon: Icons.point_of_sale),
        NavItem(
            label: 'Transactions',
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long),
        NavItem(
            label: 'Profile',
            icon: Icons.person_outline,
            activeIcon: Icons.person),
      ];
    default:
      return const [
        NavItem(
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard),
        NavItem(
            label: 'POS',
            icon: Icons.point_of_sale_outlined,
            activeIcon: Icons.point_of_sale),
        NavItem(
            label: 'Profile',
            icon: Icons.person_outline,
            activeIcon: Icons.person),
      ];
  }
}
