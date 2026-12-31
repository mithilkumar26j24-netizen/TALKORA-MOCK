import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/auth_user.dart';

/// Offline-first local authentication service backed by [SharedPreferences].
///
/// NOTE: This provides full client-side sign-up, sign-in, password reset, and
/// Google sign-in UX without requiring cloud credentials. Replace these
/// methods with Firebase Auth / Supabase / `google_sign_in` for production.
class AuthService {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static bool isValidEmail(String email) =>
      _emailRegex.hasMatch(email.trim().toLowerCase());

  static String? validateEmail(String? value) {
    final cleaned = value?.trim() ?? '';
    if (cleaned.isEmpty) return 'Please enter your email address.';
    if (!isValidEmail(cleaned)) return 'Enter a valid email address.';
    return null;
  }

  static String? validatePassword(String? value, {bool isSignUp = false}) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Please enter your password.';
    if (isSignUp && raw.length < 6) {
      return 'Use at least 6 characters for your password.';
    }
    return null;
  }

  static String? validateName(String? value) {
    final cleaned = value?.trim() ?? '';
    if (cleaned.isEmpty) return 'Please enter your full name.';
    if (cleaned.length < 2) return 'Name should be at least 2 characters.';
    return null;
  }

  /// Lightweight deterministic digest so local demo passwords aren't saved as plain text.
  /// Uses 16-bit-split arithmetic so output is identical on both Android and Web (JS).
  String _encodeSecret(String email, String password) {
    final input = 'talkora:${email.trim().toLowerCase()}:$password';
    var hash = 0x811c9dc5;
    for (final unit in utf8.encode(input)) {
      hash ^= unit;
      final low = (hash & 0xffff) * 0x0193;
      final high = ((hash >> 16) & 0xffff) * 0x0193 + (hash & 0xffff) * 0x0100;
      hash = (low + ((high & 0xffff) << 16)) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  Future<AuthUser?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.storageAuthSessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AuthUser.fromJson(decoded);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveSession(AuthUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.storageAuthSessionKey,
      jsonEncode(user.toJson()),
    );
  }

  Future<Map<String, Map<String, dynamic>>> _loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.storageAuthAccountsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded.map(
          (key, value) => MapEntry(
            key,
            value is Map<String, dynamic> ? value : <String, dynamic>{},
          ),
        );
      }
      return {};
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveAccounts(
    Map<String, Map<String, dynamic>> accounts,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.storageAuthAccountsKey,
      jsonEncode(accounts),
    );
  }

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final cleanedName = name.trim();

    final nameError = validateName(cleanedName);
    if (nameError != null) return AuthResult.failure(nameError);
    final emailError = validateEmail(normalizedEmail);
    if (emailError != null) return AuthResult.failure(emailError);
    final passError = validatePassword(password, isSignUp: true);
    if (passError != null) return AuthResult.failure(passError);

    final accounts = await _loadAccounts();
    if (accounts.containsKey(normalizedEmail)) {
      return const AuthResult.failure(
        'An account with this email already exists. Try signing in.',
      );
    }

    final userId = 'acct_${DateTime.now().microsecondsSinceEpoch}';
    accounts[normalizedEmail] = {
      'id': userId,
      'name': cleanedName,
      'email': normalizedEmail,
      'secret': _encodeSecret(normalizedEmail, password),
    };
    await _saveAccounts(accounts);

    final user = AuthUser(
      id: userId,
      name: cleanedName,
      email: normalizedEmail,
      provider: AuthProviderType.email,
      signedInAt: DateTime.now(),
    );
    await _saveSession(user);
    return AuthResult.ok(user);
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = validateEmail(normalizedEmail);
    if (emailError != null) return AuthResult.failure(emailError);
    final passError = validatePassword(password);
    if (passError != null) return AuthResult.failure(passError);

    final accounts = await _loadAccounts();
    final record = accounts[normalizedEmail];
    if (record == null) {
      return const AuthResult.failure(
        'No account found for that email. Create an account to get started.',
      );
    }

    final expected = record['secret'] as String? ?? '';
    final provided = _encodeSecret(normalizedEmail, password);
    if (expected != provided) {
      return const AuthResult.failure(
        'Incorrect password. Please try again or reset your password.',
      );
    }

    final user = AuthUser(
      id: record['id'] as String? ?? 'acct',
      name: record['name'] as String? ?? 'Learner',
      email: normalizedEmail,
      provider: AuthProviderType.email,
      signedInAt: DateTime.now(),
    );
    await _saveSession(user);
    return AuthResult.ok(user);
  }

  Future<AuthResult> signInWithGoogle({
    required String name,
    required String email,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = validateEmail(normalizedEmail);
    if (emailError != null) return AuthResult.failure(emailError);
    final cleanedName = name.trim().isEmpty
        ? normalizedEmail.split('@').first
        : name.trim();

    final user = AuthUser(
      id: 'google_${normalizedEmail.hashCode.abs()}',
      name: cleanedName,
      email: normalizedEmail,
      provider: AuthProviderType.google,
      signedInAt: DateTime.now(),
    );
    await _saveSession(user);
    return AuthResult.ok(user);
  }

  Future<AuthUser> continueAsGuest() async {
    final user = AuthUser(
      id: 'guest_local',
      name: 'Learner',
      email: '',
      provider: AuthProviderType.guest,
      signedInAt: DateTime.now(),
    );
    await _saveSession(user);
    return user;
  }

  Future<AuthResult> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = validateEmail(normalizedEmail);
    if (emailError != null) return AuthResult.failure(emailError);

    final accounts = await _loadAccounts();
    final record = accounts[normalizedEmail];
    final user = AuthUser(
      id: record?['id'] as String? ?? 'reset_pending',
      name: record?['name'] as String? ?? 'Learner',
      email: normalizedEmail,
      provider: AuthProviderType.email,
      signedInAt: DateTime.now(),
    );
    return AuthResult.ok(user);
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = validateEmail(normalizedEmail);
    if (emailError != null) return AuthResult.failure(emailError);
    final passError = validatePassword(newPassword, isSignUp: true);
    if (passError != null) return AuthResult.failure(passError);

    final accounts = await _loadAccounts();
    final existing = accounts[normalizedEmail];
    if (existing == null) {
      return const AuthResult.failure(
        'No local account matches that email yet. You can create one from Sign up.',
      );
    }

    existing['secret'] = _encodeSecret(normalizedEmail, newPassword);
    accounts[normalizedEmail] = existing;
    await _saveAccounts(accounts);

    return AuthResult.ok(
      AuthUser(
        id: existing['id'] as String? ?? 'acct',
        name: existing['name'] as String? ?? 'Learner',
        email: normalizedEmail,
        provider: AuthProviderType.email,
        signedInAt: DateTime.now(),
      ),
    );
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.storageAuthSessionKey);
  }
}
