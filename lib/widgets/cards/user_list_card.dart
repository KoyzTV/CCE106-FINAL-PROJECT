import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../common/role_badge.dart';
import '../common/user_avatar.dart';

class UserListCard extends StatelessWidget {
  final UserModel user;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback onEditRole;
  final VoidCallback onDelete;

  const UserListCard({
    super.key,
    required this.user,
    required this.onToggleActive,
    required this.onEditRole,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: context.colors.outlineVariant.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
                        user.name,
                        style: AppTypography.bodyMedium
                            .copyWith(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user.email,
                        style: AppTypography.labelMedium
                            .copyWith(color: context.colors.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: user.isActive,
                  activeColor: context.colors.success,
                  onChanged: onToggleActive,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                RoleBadge(role: user.role),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.edit_outlined,
                      color: context.colors.primary, size: 20),
                  onPressed: onEditRole,
                  tooltip: 'Edit Role',
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline,
                      color: context.colors.error, size: 20),
                  onPressed: onDelete,
                  tooltip: 'Delete User',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
