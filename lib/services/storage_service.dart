import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyEmail = 'remembered_email';
  static const String _keyPassword = 'remembered_password';
  static const String _keyRememberMe = 'remember_me';

  Future<void> saveLoginCredentials(String email, String password, bool rememberMe) async {
    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setString(_keyEmail, email);
      await prefs.setString(_keyPassword, password);
      await prefs.setBool(_keyRememberMe, true);
    } else {
      await prefs.remove(_keyEmail);
      await prefs.remove(_keyPassword);
      await prefs.setBool(_keyRememberMe, false);
    }
  }

  Future<Map<String, dynamic>> getRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool(_keyRememberMe) ?? false;
    if (rememberMe) {
      return {
        'email': prefs.getString(_keyEmail) ?? '',
        'password': prefs.getString(_keyPassword) ?? '',
        'rememberMe': true,
      };
    }
    return {
      'email': '',
      'password': '',
      'rememberMe': false,
    };
  }
}

