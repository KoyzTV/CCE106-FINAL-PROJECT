import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../utils/constants.dart';
import '../../widgets/common/role_badge.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/common/user_avatar.dart';
import '../../widgets/dialogs/change_password_dialog.dart';
import '../../widgets/dialogs/confirm_dialog.dart';
import '../../widgets/dialogs/edit_profile_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUserModel;

    if (user == null) {
      return const Center(child: Text('User profile not loaded.'));
    }

    final createdDateStr = DateFormat('MMMM dd, yyyy').format(user.createdAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isSmallPhone = width < 360;
            final isNarrow = width < 420;

            final cardRadius = isSmallPhone ? 18.0 : 24.0;
            final cardPadding = isSmallPhone ? 14.0 : (isNarrow ? 16.0 : 24.0);
            final headerPadding =
                isSmallPhone ? 16.0 : (isNarrow ? 20.0 : 32.0);
            final avatarRadius = isSmallPhone ? 40.0 : (isNarrow ? 48.0 : 64.0);

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallPhone ? 8 : (isNarrow ? 12 : 24),
                      vertical: 16,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 700),
                        child: Column(
                          children: [
                            _ProfileHeaderCard(
                              user: user,
                              radius: cardRadius,
                              padding: headerPadding,
                              avatarRadius: avatarRadius,
                              isNarrow: isNarrow,
                            ),
                            const SizedBox(height: 24),
                            _AccountInfoCard(
                              user: user,
                              createdDateStr: createdDateStr,
                              radius: cardRadius,
                              padding: cardPadding,
                              isSmallPhone: isSmallPhone,
                            ),
                            const SizedBox(height: 24),
                            _AboutCard(
                              radius: cardRadius,
                              padding: cardPadding,
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _LogoutBar(isSmallPhone: isSmallPhone),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  final UserModel user;
  final double radius;
  final double padding;
  final double avatarRadius;
  final bool isNarrow;

  const _ProfileHeaderCard({
    required this.user,
    required this.radius,
    required this.padding,
    required this.avatarRadius,
    required this.isNarrow,
  });

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);

    final success = await auth.updateProfileImage(source);
    if (!context.mounted) return;

    // A false result with no error message means the picker was dismissed.
    if (success) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Profile picture updated.'),
          backgroundColor: context.colors.success,
        ),
      );
    } else if (auth.errorMessage != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage!),
          backgroundColor: context.colors.error,
        ),
      );
    }
  }

  void _showImageSourceSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Update Profile Picture',
                  style: AppTypography.titleLarge
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(context, ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(context, ImageSource.camera);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUploading = context.select<AuthProvider, bool>(
      (a) => a.isUploadingImage,
    );

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: context.colors.outlineVariant.withOpacity(0.3)),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          children: [
            _buildAvatar(context, isUploading),
            const SizedBox(height: 20),
            Text(
              user.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.headlineMediumMobile.copyWith(
                fontWeight: FontWeight.w800,
                color: context.colors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '@${user.displayUsername}',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium
                  .copyWith(color: context.colors.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(
              user.email,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyLarge
                  .copyWith(color: context.colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                RoleBadge(role: user.role),
                StatusBadge(
                  label: user.isActive ? 'Active' : 'Disabled',
                  isSuccess: user.isActive,
                  isError: !user.isActive,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                SizedBox(
                  width: isNarrow ? double.infinity : 180,
                  child: FilledButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => EditProfileDialog(user: user),
                    ),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Profile'),
                  ),
                ),
                SizedBox(
                  width: isNarrow ? double.infinity : 210,
                  child: OutlinedButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => const ChangePasswordDialog(),
                    ),
                    icon: const Icon(Icons.lock_reset_outlined),
                    label: const Text('Change Password'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(BuildContext context, bool isUploading) {
    return Stack(
      children: [
        UserAvatar(
          imageUrl: user.profileImageUrl,
          name: user.name,
          radius: avatarRadius,
        ),
        if (isUploading)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.45),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Material(
            color: context.colors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: isUploading ? null : () => _showImageSourceSheet(context),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.photo_camera_outlined,
                  size: avatarRadius * 0.34,
                  color: context.colors.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountInfoCard extends StatelessWidget {
  final UserModel user;
  final String createdDateStr;
  final double radius;
  final double padding;
  final bool isSmallPhone;

  const _AccountInfoCard({
    required this.user,
    required this.createdDateStr,
    required this.radius,
    required this.padding,
    required this.isSmallPhone,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: context.colors.outlineVariant.withOpacity(0.3)),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Account Information',
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.bold,
                color: context.colors.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            _DetailRow(
              icon: Icons.alternate_email,
              label: 'Username',
              value: user.displayUsername,
              isSmallPhone: isSmallPhone,
            ),
            const Divider(height: 32),
            _DetailRow(
              icon: Icons.phone_outlined,
              label: 'Phone Number',
              value: user.phone.isNotEmpty ? user.phone : 'Not provided',
              isSmallPhone: isSmallPhone,
            ),
            const Divider(height: 32),
            _DetailRow(
              icon: Icons.calendar_today_outlined,
              label: 'Created Date',
              value: createdDateStr,
              isSmallPhone: isSmallPhone,
            ),
            const Divider(height: 32),
            _DetailRow(
              icon: Icons.perm_identity_outlined,
              label: 'User ID',
              value: user.id,
              isSmallPhone: isSmallPhone,
            ),
            const Divider(height: 32),
            _DetailRow(
              icon: Icons.assignment_ind_outlined,
              label: 'User Role',
              value: user.role.name.toUpperCase(),
              isSmallPhone: isSmallPhone,
            ),
            const Divider(height: 32),
            _DetailRow(
              icon: Icons.info_outline,
              label: 'App Version',
              value: AppConstants.appVersion,
              isSmallPhone: isSmallPhone,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isSmallPhone;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isSmallPhone,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: isSmallPhone ? 18 : 20, color: context.colors.primary),
        SizedBox(width: isSmallPhone ? 10 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.labelMedium
                    .copyWith(color: context.colors.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AboutCard extends StatelessWidget {
  final double radius;
  final double padding;

  const _AboutCard({required this.radius, required this.padding});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: context.colors.outlineVariant.withOpacity(0.3)),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About',
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.bold,
                color: context.colors.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'MiniMarket POS helps your team manage inventory, sales, and '
              'reporting with secure role-based access.',
              style: AppTypography.bodyLarge
                  .copyWith(color: context.colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoutBar extends StatelessWidget {
  final bool isSmallPhone;

  const _LogoutBar({required this.isSmallPhone});

  void _confirmLogout(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    showDialog<void>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: 'Confirm Logout',
        content: 'Are you sure you want to sign out of MiniMarket POS?',
        confirmText: 'Logout',
        isDestructive: true,
        onConfirm: () {
          cartProvider.clearCart();
          authProvider.signOut();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isSmallPhone ? 12 : 16),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        boxShadow: [
          BoxShadow(
            color: context.colors.onSurface.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout, size: 24),
            label: const Text(
              'Logout',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 54),
              backgroundColor: context.colors.error,
              foregroundColor: context.colors.onError,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
          ),
        ),
      ),
    );
  }
}
