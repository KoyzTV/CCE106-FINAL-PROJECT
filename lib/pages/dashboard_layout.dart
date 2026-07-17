// lib/pages/dashboard_layout.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../utils/responsive.dart';
import '../widgets/navigation/app_bottom_nav_bar.dart';
import '../widgets/navigation/app_nav_rail.dart';
import '../widgets/navigation/app_side_nav.dart';
import '../widgets/navigation/app_top_bar.dart';
import 'admin/admin_dashboard.dart';
import 'manager/manager_dashboard.dart';
import 'cashier/cashier_dashboard.dart';
import 'products.dart';
import 'sales.dart';
import 'transactions.dart';
import 'reports.dart';
import 'profile.dart';
import 'users.dart';

class DashboardLayout extends StatefulWidget {
  const DashboardLayout({super.key});

  @override
  State<DashboardLayout> createState() => _DashboardLayoutState();
}

class _DashboardLayoutState extends State<DashboardLayout> {
  int _selectedIndex = 0;

  void _onNavigateToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  int _getMaxTabs(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 5;
      case UserRole.manager:
        return 4;
      case UserRole.cashier:
        return 4;
      default:
        return 3;
    }
  }

  Widget _getScreen(UserRole role) {
    switch (role) {
      case UserRole.admin:
        switch (_selectedIndex) {
          case 0:
            return AdminDashboardScreen(onNavigateToTab: _onNavigateToTab);
          case 1:
            return const ProductsScreen(hideAddToCart: true);
          case 2:
            return const ReportsScreen();
          case 3:
            return const UsersScreen();
          case 4:
            return const ProfileScreen();
          default:
            return const ProfileScreen();
        }
      case UserRole.manager:
        switch (_selectedIndex) {
          case 0:
            return ManagerDashboardScreen(onNavigateToTab: _onNavigateToTab);
          case 1:
            return const ProductsScreen(hideAddToCart: true);
          case 2:
            return const ReportsScreen();
          case 3:
            return const ProfileScreen();
          default:
            return const ProfileScreen();
        }
      case UserRole.cashier:
        switch (_selectedIndex) {
          case 0:
            return CashierDashboardScreen(onNavigateToTab: _onNavigateToTab);
          case 1:
            return const SalesScreen();
          case 2:
            return const TransactionsScreen();
          case 3:
            return const ProfileScreen();
          default:
            return const ProfileScreen();
        }
      default:
        return const ProfileScreen();
    }
  }

  String _getDesktopTitle(UserRole role) {
    switch (role) {
      case UserRole.admin:
        switch (_selectedIndex) {
          case 0:
            return 'Admin Dashboard';
          case 1:
            return 'Products Management';
          case 2:
            return 'Analytics & Reports';
          case 3:
            return 'Users Management';
          case 4:
            return 'Profile Settings';
          default:
            return 'Profile';
        }
      case UserRole.manager:
        switch (_selectedIndex) {
          case 0:
            return 'Manager Dashboard';
          case 1:
            return 'Products Management';
          case 2:
            return 'Analytics & Reports';
          case 3:
            return 'Profile Settings';
          default:
            return 'Profile';
        }
      case UserRole.cashier:
        switch (_selectedIndex) {
          case 0:
            return 'Cashier Dashboard';
          case 1:
            return 'Point of Sale';
          case 2:
            return 'Transaction History';
          case 3:
            return 'Profile Settings';
          default:
            return 'Profile';
        }
      default:
        return 'Profile';
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUserModel;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final maxTabs = _getMaxTabs(user.role);
    if (_selectedIndex >= maxTabs) {
      _selectedIndex = 0;
    }

    switch (Responsive.deviceType(context)) {
      case DeviceType.desktop:
        return Scaffold(
          body: Row(
            children: [
              AppSideNav(
                selectedIndex: _selectedIndex,
                onTap: _onNavigateToTab,
                user: user,
              ),
              Expanded(
                child: Column(
                  children: [
                    AppDesktopTopBar(
                      user: user,
                      title: _getDesktopTitle(user.role),
                    ),
                    const Divider(),
                    Expanded(
                      child: _getScreen(user.role),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

      case DeviceType.tablet:
        return Scaffold(
          body: Row(
            children: [
              AppNavRail(
                selectedIndex: _selectedIndex,
                onTap: _onNavigateToTab,
                user: user,
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: Column(
                  children: [
                    AppDesktopTopBar(
                      user: user,
                      title: _getDesktopTitle(user.role),
                    ),
                    const Divider(),
                    Expanded(
                      child: _getScreen(user.role),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

      case DeviceType.mobile:
        return Scaffold(
          appBar: AppTopBar(user: user),
          body: SafeArea(
            child: _getScreen(user.role),
          ),
          bottomNavigationBar: AppBottomNavBar(
            selectedIndex: _selectedIndex,
            onTap: _onNavigateToTab,
            role: user.role,
          ),
        );
    }
  }
}
