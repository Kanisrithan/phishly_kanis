import '../models/user_model.dart';

/// Result returned from authentication actions.
class AuthResult {
  const AuthResult({required this.success, this.errorMessage, this.user});

  final bool success;
  final String? errorMessage;
  final UserModel? user;
}

/// In-memory authentication service for Phishly.
/// Replace with Firebase Auth or a REST API backend for production.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final List<UserModel> _users = [
    UserModel(
      fullName: 'Priya Sharma',
      email: 'demo@phishly.app',
      password: 'Password123',
      joinedAt: DateTime(2026, 1, 12),
      role: UserRole.user,
    ),
    UserModel(
      fullName: 'Phishly Admin',
      email: 'admin@phishly.app',
      password: 'Admin123!',
      joinedAt: DateTime(2026, 1, 1),
      role: UserRole.admin,
    ),
  ];

  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  List<UserModel> get allUsers => List.unmodifiable(_users);

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  String? validateFullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your full name';
    if (v.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email address';
    if (!_emailRegex.hasMatch(v)) return 'Please enter a valid email address';
    return null;
  }

  String? validatePassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please enter your password';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String? validateConfirmPassword(String? value, String original) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please confirm your password';
    if (v != original) return 'Passwords do not match';
    return null;
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    final normalizedEmail = email.trim().toLowerCase();

    for (final user in _users) {
      if (user.email.toLowerCase() == normalizedEmail) {
        if (user.password == password) {
          _currentUser = user;
          return AuthResult(success: true, user: user);
        }
        return const AuthResult(
          success: false,
          errorMessage: 'Incorrect password. Please try again.',
        );
      }
    }

    return const AuthResult(
      success: false,
      errorMessage: 'No account found for this email. Please register first.',
    );
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    final normalizedEmail = email.trim().toLowerCase();

    final exists = _users.any((u) => u.email.toLowerCase() == normalizedEmail);
    if (exists) {
      return const AuthResult(
        success: false,
        errorMessage: 'An account with this email already exists.',
      );
    }

    final newUser = UserModel(
      fullName: fullName.trim(),
      email: normalizedEmail,
      password: password,
      joinedAt: DateTime.now(),
    );
    _users.add(newUser);
    _currentUser = newUser;

    return AuthResult(success: true, user: newUser);
  }

  void logout() {
    _currentUser = null;
  }
}
