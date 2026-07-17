import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../services/cloudinary_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../models/user_model.dart';

enum AuthStatus { uninitialized, authenticated, authenticating, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  AuthStatus _status = AuthStatus.uninitialized;
  UserModel? _currentUserModel;
  String? _errorMessage;
  bool _isSavingProfile = false;
  bool _isUploadingImage = false;
  bool _isChangingPassword = false;

  AuthStatus get status => _status;
  UserModel? get currentUserModel => _currentUserModel;
  String? get errorMessage => _errorMessage;
  bool get isSavingProfile => _isSavingProfile;
  bool get isUploadingImage => _isUploadingImage;
  bool get isChangingPassword => _isChangingPassword;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    _authService.userStream.listen((User? firebaseUser) async {
      if (firebaseUser == null) {
        _status = AuthStatus.unauthenticated;
        _currentUserModel = null;
        notifyListeners();
      } else {
        await _fetchUserProfile(firebaseUser);
      }
    });
  }

  Future<void> _fetchUserProfile(User firebaseUser) async {
    try {
      final usersList = await _firestoreService.getUsers().first;
      final existingUserIndex = usersList.indexWhere((u) => u.id == firebaseUser.uid);
      UserModel doc;
      if (existingUserIndex >= 0) {
        doc = usersList[existingUserIndex];
      } else {
        doc = UserModel(
          id: firebaseUser.uid,
          name: firebaseUser.displayName ?? firebaseUser.email?.split('@')[0] ?? 'Staff',
          email: firebaseUser.email ?? '',
          phone: firebaseUser.phoneNumber ?? '',
          profileImageUrl: firebaseUser.photoURL ?? '',
          role: UserRole.cashier,
          createdAt: DateTime.now(),
          isActive: true,
        );
        await _firestoreService.saveUser(doc);
      }

      _currentUserModel = doc;
      _status = AuthStatus.authenticated;
      _errorMessage = null;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Failed to fetch user profile: $e';
    }
    notifyListeners();
  }

  Future<bool> signIn(String email, String password, bool rememberMe) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final credentials = await _authService.signInWithEmail(email, password);
      if (credentials.user != null) {
        await _storageService.saveLoginCredentials(email, password, rememberMe);
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = e.message ?? 'An error occurred during sign in.';
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = e.toString();
    }
    notifyListeners();
    return false;
  }

  Future<bool> signInWithGoogle() async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final credentials = await _authService.signInWithGoogle();
      if (credentials != null && credentials.user != null) {
        return true;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = e.toString();
    }
    notifyListeners();
    return false;
  }

  Future<void> signOut() async {
    _status = AuthStatus.unauthenticated;
    _currentUserModel = null;
    await _authService.signOut();
    notifyListeners();
  }

  Future<Map<String, dynamic>> getRememberedCredentials() {
    return _storageService.getRememberedCredentials();
  }

  // ===========================================================================
  // Profile management
  // ===========================================================================

  /// Persist edited profile fields to Firestore and refresh local state.
  ///
  /// Changing the email address requires a recent login, so [currentPassword]
  /// must be supplied whenever [email] differs from the current address.
  /// Firebase sends a verification link to the new address; the Firestore
  /// document is updated immediately so the UI stays consistent.
  Future<bool> updateProfile({
    required String name,
    required String username,
    required String phone,
    String? email,
    String? currentPassword,
  }) async {
    final current = _currentUserModel;
    if (current == null) {
      _errorMessage = 'No user profile loaded.';
      notifyListeners();
      return false;
    }

    _isSavingProfile = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final wantsEmailChange = email != null &&
          email.isNotEmpty &&
          email.trim().toLowerCase() != current.email.trim().toLowerCase();

      if (wantsEmailChange) {
        if (currentPassword == null || currentPassword.isEmpty) {
          throw FirebaseAuthException(
            code: 'requires-recent-login',
            message: 'Your current password is required to change your email.',
          );
        }
        await _authService.reauthenticate(currentPassword);
        await _authService.updateEmail(email.trim());
      }

      final updated = current.copyWith(
        name: name.trim(),
        username: username.trim(),
        phone: phone.trim(),
        email: wantsEmailChange ? email.trim() : current.email,
      );

      await _firestoreService.updateUser(updated);

      _currentUserModel = updated;
      _isSavingProfile = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _authErrorMessage(e);
      _isSavingProfile = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Failed to update profile: $e';
      _isSavingProfile = false;
      notifyListeners();
      return false;
    }
  }

  /// Uploads a new avatar to Cloudinary and stores the URL on the user doc.
  Future<bool> updateProfileImage(ImageSource source) async {
    final current = _currentUserModel;
    if (current == null) {
      _errorMessage = 'No user profile loaded.';
      notifyListeners();
      return false;
    }

    _isUploadingImage = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = await _cloudinaryService.pickAndUploadImage(source: source);

      // A null url means the user dismissed the picker — not an error.
      if (url == null) {
        _isUploadingImage = false;
        notifyListeners();
        return false;
      }

      final updated = current.copyWith(profileImageUrl: url);
      await _firestoreService.updateUser(updated);

      _currentUserModel = updated;
      _isUploadingImage = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to upload image: $e';
      _isUploadingImage = false;
      notifyListeners();
      return false;
    }
  }

  /// Re-authenticates with [currentPassword] then sets [newPassword].
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _isChangingPassword = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.reauthenticate(currentPassword);
      await _authService.updatePassword(newPassword);

      // Keep "remember me" credentials in sync so auto-fill does not break.
      final remembered = await _storageService.getRememberedCredentials();
      if (remembered['rememberMe'] == true) {
        await _storageService.saveLoginCredentials(
          _currentUserModel?.email ?? '',
          newPassword,
          true,
        );
      }

      _isChangingPassword = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _authErrorMessage(e);
      _isChangingPassword = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Failed to change password: $e';
      _isChangingPassword = false;
      notifyListeners();
      return false;
    }
  }

  /// Maps Firebase error codes to messages that are safe to show a cashier.
  String _authErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
        return 'The current password you entered is incorrect.';
      case 'weak-password':
        return 'That password is too weak. Use at least 8 characters.';
      case 'requires-recent-login':
        return 'Please sign in again before making this change.';
      case 'email-already-in-use':
        return 'That email address is already registered.';
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? 'Authentication error (${e.code}).';
    }
  }
}

