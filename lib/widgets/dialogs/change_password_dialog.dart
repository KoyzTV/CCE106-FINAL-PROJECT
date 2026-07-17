import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../utils/responsive.dart';
import '../../utils/validators.dart';
import '../forms/app_text_field.dart';

/// Verifies the current password, then updates the Firebase Auth password.
class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _newController.addListener(_onNewPasswordChanged);
  }

  @override
  void dispose() {
    _newController.removeListener(_onNewPasswordChanged);
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onNewPasswordChanged() => setState(() {});

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final success = await auth.changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
    );

    if (!mounted) return;

    if (success) {
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Password changed successfully.'),
          backgroundColor: context.colors.success,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Failed to change password.'),
          backgroundColor: context.colors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isBusy = auth.isChangingPassword;

    return AlertDialog(
      title: Text(
        'Change Password',
        style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: Responsive.dialogWidth(context, 440),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: _currentController,
                  labelText: 'Current Password',
                  hintText: 'Enter your current password',
                  obscureText: _obscureCurrent,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: _visibilityToggle(
                    obscured: _obscureCurrent,
                    onPressed: () =>
                        setState(() => _obscureCurrent = !_obscureCurrent),
                  ),
                  validator: (v) =>
                      Validators.required(v, field: 'Current password'),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _newController,
                  labelText: 'New Password',
                  hintText: 'At least 8 characters, letters and numbers',
                  obscureText: _obscureNew,
                  prefixIcon: const Icon(Icons.lock_reset_outlined),
                  suffixIcon: _visibilityToggle(
                    obscured: _obscureNew,
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                  validator: (v) {
                    final base = Validators.password(v);
                    if (base != null) return base;
                    if (v == _currentController.text) {
                      return 'New password must differ from the current one.';
                    }
                    return null;
                  },
                ),
                if (_newController.text.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _StrengthMeter(
                      strength: _newController.text.passwordStrength),
                ],
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirmController,
                  labelText: 'Confirm New Password',
                  hintText: 'Re-enter the new password',
                  obscureText: _obscureConfirm,
                  prefixIcon: const Icon(Icons.check_circle_outline),
                  suffixIcon: _visibilityToggle(
                    obscured: _obscureConfirm,
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  validator: (v) =>
                      Validators.confirmPassword(v, _newController.text),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isBusy ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: isBusy ? null : _submit,
          child: isBusy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Update Password'),
        ),
      ],
    );
  }

  Widget _visibilityToggle({
    required bool obscured,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: Icon(
        obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
      onPressed: onPressed,
    );
  }
}

class _StrengthMeter extends StatelessWidget {
  final PasswordStrength strength;

  const _StrengthMeter({required this.strength});

  @override
  Widget build(BuildContext context) {
    final (label, color, filled) = switch (strength) {
      PasswordStrength.weak => ('Weak', context.colors.error, 1),
      PasswordStrength.fair => ('Fair', context.colors.tertiary, 2),
      PasswordStrength.strong => ('Strong', context.colors.success, 3),
    };

    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          Expanded(
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                color: i < filled ? color : context.colors.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          if (i < 2) const SizedBox(width: 6),
        ],
        const SizedBox(width: 10),
        Text(
          label,
          style: AppTypography.labelMedium
              .copyWith(color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
