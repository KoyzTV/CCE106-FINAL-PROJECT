import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { admin, manager, cashier }

class UserModel {
  final String id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String profileImageUrl;
  final UserRole role;
  final DateTime createdAt;
  final bool isActive;

  UserModel({
    required this.id,
    required this.name,
    this.username = '',
    required this.email,
    required this.phone,
    required this.profileImageUrl,
    required this.role,
    required this.createdAt,
    required this.isActive,
  });

  /// Falls back to the email local-part when no username has been set yet,
  /// so existing documents created before this field render sensibly.
  String get displayUsername {
    if (username.isNotEmpty) return username;
    if (email.contains('@')) return email.split('@').first;
    return name;
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    UserRole parsedRole = UserRole.cashier;
    if (map['role'] == 'admin') {
      parsedRole = UserRole.admin;
    } else if (map['role'] == 'manager') {
      parsedRole = UserRole.manager;
    }

    return UserModel(
      id: documentId,
      name: map['name'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      profileImageUrl: map['profileImageUrl'] ?? '',
      role: parsedRole,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'username': username,
      'email': email,
      'phone': phone,
      'profileImageUrl': profileImageUrl,
      'role': role.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
    };
  }

  UserModel copyWith({
    String? name,
    String? username,
    String? email,
    String? phone,
    String? profileImageUrl,
    UserRole? role,
    bool? isActive,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      role: role ?? this.role,
      createdAt: createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
