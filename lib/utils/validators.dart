import '../../utils/constants.dart';

class Validators {
  Validators._();

  static final RegExp _emailPattern =
      RegExp(r'^[\w\.\-\+]+@([\w\-]+\.)+[a-zA-Z]{2,}$');
  static final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9._-]+$');
  static final RegExp _phonePattern = RegExp(r'^[0-9+\-\s()]+$');

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required.';
    return null;
  }

  static String? fullName(String? value) {
    final missing = required(value, field: 'Full name');
    if (missing != null) return missing;
    if (value!.trim().length < 2) {
      return 'Full name must be at least 2 characters.';
    }
    return null;
  }

  static String? username(String? value) {
    final missing = required(value, field: 'Username');
    if (missing != null) return missing;

    final trimmed = value!.trim();
    if (trimmed.length < AppConstants.minUsernameLength) {
      return 'Username must be at least '
          '${AppConstants.minUsernameLength} characters.';
    }
    if (!_usernamePattern.hasMatch(trimmed)) {
      return 'Use only letters, numbers, dots, dashes or underscores.';
    }
    return null;
  }

  static String? email(String? value) {
    final missing = required(value, field: 'Email');
    if (missing != null) return missing;
    if (!_emailPattern.hasMatch(value!.trim())) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();
    if (!_phonePattern.hasMatch(trimmed)) {
      return 'Enter a valid phone number.';
    }
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length < AppConstants.minPhoneDigits) {
      return 'Phone number is too short.';
    }
    return null;
  }

  static String? password(String? value) {
    final missing = required(value, field: 'Password');
    if (missing != null) return missing;

    final password = value!;
    if (password.length < AppConstants.minPasswordLength) {
      return 'Password must be at least '
          '${AppConstants.minPasswordLength} characters.';
    }
    if (!password.contains(RegExp(r'[A-Za-z]'))) {
      return 'Password must contain at least one letter.';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    final missing = required(value, field: 'Confirm password');
    if (missing != null) return missing;
    if (value != original) return 'Passwords do not match.';
    return null;
  }
}

enum PasswordStrength { weak, fair, strong }

extension PasswordStrengthX on String {
  PasswordStrength get passwordStrength {
    final meetsPolicy = length >= AppConstants.minPasswordLength &&
        contains(RegExp(r'[A-Za-z]')) &&
        contains(RegExp(r'[0-9]'));
    if (!meetsPolicy) return PasswordStrength.weak;

    var score = 0;
    if (contains(RegExp(r'[a-z]'))) score++;
    if (contains(RegExp(r'[A-Z]'))) score++;
    if (contains(RegExp(r'[0-9]'))) score++;
    if (contains(RegExp(r'[^A-Za-z0-9]'))) score++;
    if (length >= AppConstants.strongPasswordLength) score++;

    if (score >= 4) return PasswordStrength.strong;
    return PasswordStrength.fair;
  }
}
