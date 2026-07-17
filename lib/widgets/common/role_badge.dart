import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';

class RoleBadge extends StatelessWidget {
  final UserRole role;

  const RoleBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (role) {
      case UserRole.admin:
        color = context.colors.primary;
        label = 'ADMIN';
        break;
      case UserRole.manager:
        color = context.colors.secondary;
        label = 'MANAGER';
        break;
      case UserRole.cashier:
        color = context.colors.success;
        label = 'CASHIER';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        label,
        style: AppTypography.labelMedium.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
