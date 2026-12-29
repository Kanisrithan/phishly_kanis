/// Role assigned to a Phishly user for role-based access control (RBAC).
enum UserRole { user, admin }

/// Represents a registered Phishly user.
class UserModel {
  const UserModel({
    required this.fullName,
    required this.email,
    required this.password,
    required this.joinedAt,
    this.role = UserRole.user,
  });

  final String fullName;
  final String email;
  final String password;
  final DateTime joinedAt;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;

  String get firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'User';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
