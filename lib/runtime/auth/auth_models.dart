part of 'package:unispace/app/unispace_runtime.dart';

enum UniRole { student, teacher, admin }

extension UniRoleX on UniRole {
  String get value => switch (this) {
    UniRole.student => 'student',
    UniRole.teacher => 'teacher',
    UniRole.admin => 'admin',
  };

  String get label => switch (this) {
    UniRole.student => 'Student',
    UniRole.teacher => 'Teacher',
    UniRole.admin => 'Admin',
  };

  String get emojiLabel => switch (this) {
    UniRole.student => '🎓 Student',
    UniRole.teacher => '👨‍🏫 Teacher',
    UniRole.admin => '🛠️ Admin',
  };

  String get defaultPage => switch (this) {
    UniRole.student => 'home',
    UniRole.teacher => 'teacher-dashboard',
    UniRole.admin => 'admin-dashboard',
  };

  String get defaultName => switch (this) {
    UniRole.student => 'Student User',
    UniRole.teacher => 'Teacher User',
    UniRole.admin => 'Admin User',
  };

  String get initials => switch (this) {
    UniRole.student => 'ST',
    UniRole.teacher => 'TR',
    UniRole.admin => 'AD',
  };
}

UniRole? detectRoleFromName(String? role) {
  switch ((role ?? '').toLowerCase().trim()) {
    case 'student':
      return UniRole.student;
    case 'teacher':
      return UniRole.teacher;
    case 'admin':
      return UniRole.admin;
    default:
      return null;
  }
}

class AuthSession {
  final String id;
  final String fullName;
  final String email;
  final UniRole role;
  final String? department;
  final String? profileId;
  final String? phone;

  const AuthSession({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.department,
    this.profileId,
    this.phone,
  });

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return role.initials;
    if (parts.length == 1)
      return parts.first
          .substring(0, math.min(parts.first.length, 2))
          .toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

enum AuthView { login, signup }
