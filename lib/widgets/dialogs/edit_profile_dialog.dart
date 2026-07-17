import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../utils/responsive.dart';
import '../../utils/validators.dart';
import '../forms/app_text_field.dart';

class EditProfileDialog extends StatefulWidget {
  final UserModel user;

  const EditProfileDialog({super.key, required this.user});

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  final _currentPasswordController = TextEditingController();

  bool _obscureCurrentPassword = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _usernameController =
        TextEditingController(text: widget.user.displayUsername);
    _emailController = TextEditingController(text: widget.user.email);
    _phoneController = TextEditingController(text: widget.user.phone);

    // Re-render so the password field appears as soon as the email diverges.
    _emailController.addListener(_onEmailChanged);
  }

  @override
  void dispose() {
    _emailController.removeListener(_onEmailChanged);
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    super.dispose();
  }

  void _onEmailChanged() {
    final changed = _emailChanged;
    if (changed != _lastEmailChanged) {
      setState(() => _lastEmailChanged = changed);
    }
  }

  bool _lastEmailChanged = false;

  bool get _emailChanged =>
      _emailController.text.trim().toLowerCase() !=
      widget.user.email.trim().toLowerCase();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final success = await auth.updateProfile(
      name: _nameController.text,
      username: _usernameController.text,
      phone: _phoneController.text,
      email: _emailController.text,
      currentPassword: _emailChanged ? _currentPasswordController.text : null,
    );

    if (!mounted) return;

    if (success) {
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _emailChanged
                ? 'Profile updated. Check your new inbox to verify the email.'
                : 'Profile updated successfully.',
          ),
          backgroundColor: context.colors.success,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Failed to update profile.'),
          backgroundColor: context.colors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isSaving = auth.isSavingProfile;

    return AlertDialog(
      title: Text(
        'Edit Profile',
        style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: Responsive.dialogWidth(context, 440),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: _nameController,
                  labelText: 'Full Name',
                  hintText: 'e.g. Juan Dela Cruz',
                  prefixIcon: const Icon(Icons.person_outline),
                  validator: Validators.fullName,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _usernameController,
                  labelText: 'Username',
                  hintText: 'e.g. juan.delacruz',
                  prefixIcon: const Icon(Icons.alternate_email),
                  validator: Validators.username,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _emailController,
                  labelText: 'Email',
                  hintText: 'name@example.com',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: const Icon(Icons.mail_outline),
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _phoneController,
                  labelText: 'Phone Number',
                  hintText: 'Optional',
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_outlined),
                  validator: Validators.phone,
                ),
                if (_emailChanged) ...[
                  const SizedBox(height: 16),
                  _buildEmailChangeNotice(),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _currentPasswordController,
                    labelText: 'Current Password',
                    hintText: 'Required to change email',
                    obscureText: _obscureCurrentPassword,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureCurrentPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(
                        () =>
                            _obscureCurrentPassword = !_obscureCurrentPassword,
                      ),
                    ),
                    validator: (v) =>
                        Validators.required(v, field: 'Current password'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: isSaving ? null : _save,
          child: isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save Changes'),
        ),
      ],
    );
  }

  Widget _buildEmailChangeNotice() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.primaryContainer.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: context.colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'A verification link will be sent to your new email address.',
              style: AppTypography.labelMedium
                  .copyWith(color: context.colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
