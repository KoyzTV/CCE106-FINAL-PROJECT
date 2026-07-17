import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class UserProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  List<UserModel> _users = [];
  bool _isLoading = false;
  String _searchQuery = '';
  UserRole? _roleFilter;

  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  UserRole? get roleFilter => _roleFilter;

  List<UserModel> get filteredUsers {
    return _users.where((u) {
      final matchesSearch =
          u.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              u.email.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesRole = _roleFilter == null || u.role == _roleFilter;

      return matchesSearch && matchesRole;
    }).toList();
  }

  UserProvider() {
    _loadUsers();
  }

  void _loadUsers() {
    _isLoading = true;

    _firestoreService.getUsers().listen((list) {
      _users = list;
      _isLoading = false;
      notifyListeners();
    });
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setRoleFilter(UserRole? role) {
    _roleFilter = role;
    notifyListeners();
  }

  Future<bool> createStaffUser({
    required String name,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Create Firebase Authentication account
      final credential = await _authService.createUserWithEmail(
        email,
        password,
      );

      final firebaseUser = credential.user;

      if (firebaseUser == null) {
        throw Exception("Failed to create Firebase user.");
      }

      final newUser = UserModel(
        id: firebaseUser.uid,
        name: name,
        email: email,
        phone: phone,
        profileImageUrl: '',
        role: role,
        createdAt: DateTime.now(),
        isActive: true,
      );
      await _firestoreService.saveUser(newUser);

      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      debugPrint("Create Staff Error: $e");

      _isLoading = false;
      notifyListeners();

      return false;
    }
  }

  Future<void> updateUserStatus(
    UserModel user,
    bool isActive,
  ) async {
    await _firestoreService.updateUser(
      user.copyWith(isActive: isActive),
    );
  }

  Future<void> updateUserRole(
    UserModel user,
    UserRole role,
  ) async {
    await _firestoreService.updateUser(
      user.copyWith(role: role),
    );
  }

  Future<void> deleteUser(String userId) async {
    await _firestoreService.deleteUser(userId);
  }
}
