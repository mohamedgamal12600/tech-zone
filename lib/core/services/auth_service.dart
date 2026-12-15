// auth_service.dart
// Local, offline authentication.
//
// Accounts and the active session are kept on the device with
// [SharedPreferences], so the app starts and works with no backend, no API key
// and no network. The public API mirrors the previous remote implementation
// (`currentUser`, `authStateChanges`, `signIn...`, `createUser...`,
// `updateProfile`, `signOut`) so screens and state models stay unchanged.

import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/app_user.dart';

/// Error raised by [AuthService] with a stable [code] the UI can translate.
class AuthException implements Exception {
  const AuthException(this.code, this.message);

  /// Machine readable code, e.g. `user-not-found`.
  final String code;

  /// Human readable, already user friendly message.
  final String message;

  @override
  String toString() => message;
}

/// Offline auth + profile storage.
class AuthService {
  AuthService._();

  /// Shared instance used by [AuthModel] and the app bootstrap.
  static final AuthService instance = AuthService._();

  static const _usersKey = 'tz.auth.users';
  static const _sessionKey = 'tz.auth.session';
  static const _salt = 'techzone.local.v1';

  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();

  AppUser? _currentUser;

  /// The signed-in user, or `null`.
  AppUser? get currentUser => _currentUser;

  /// `true` when a session is active.
  bool get isSignedIn => _currentUser != null;

  /// Emits on every sign-in, profile change and sign-out.
  Stream<AppUser?> get authStateChanges => _controller.stream;

  /// Loads preferences and restores the previous session. Safe to call twice.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    if (_currentUser != null) return;
    final uid = prefs.getString(_sessionKey);
    if (uid == null) return;
    final record = (await _users())[uid];
    if (record == null) {
      await prefs.remove(_sessionKey);
      return;
    }
    _currentUser = AppUser.fromMap(record);
  }

  /// Signs in an existing account.
  Future<AppUser> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    await init();
    final normalized = email.trim().toLowerCase();
    final record = await _findByEmail(normalized);
    if (record == null) {
      throw const AuthException(
        'user-not-found',
        'No account found for that email.',
      );
    }
    if (record['passwordHash'] != _hash(normalized, password)) {
      throw const AuthException('wrong-password', 'Incorrect password.');
    }
    final user = AppUser.fromMap(record);
    await _setSession(user);
    return user;
  }

  /// Creates an account and signs it in.
  Future<AppUser> createUserWithEmailAndPassword(
    String email,
    String password,
    String fullName,
  ) async {
    await init();
    final normalized = email.trim().toLowerCase();
    if (await _findByEmail(normalized) != null) {
      throw const AuthException(
        'email-already-in-use',
        'An account already exists for that email.',
      );
    }
    if (password.length < 6) {
      throw const AuthException(
        'weak-password',
        'Password is too weak (minimum 6 characters).',
      );
    }

    final user = AppUser(
      uid: _newUid(),
      email: normalized,
      displayName: fullName.trim().isEmpty ? null : fullName.trim(),
      createdAt: DateTime.now(),
    );

    final users = await _users();
    users[user.uid] = {
      ...user.toMap(),
      'passwordHash': _hash(normalized, password),
    };
    await _saveUsers(users);
    await _setSession(user);
    return user;
  }

  /// Updates the stored profile of the signed-in user.
  Future<AppUser?> updateProfile({String? fullName}) async {
    await init();
    final current = _currentUser;
    if (current == null) return null;

    final updated = current.copyWith(
      displayName:
          (fullName == null || fullName.trim().isEmpty)
              ? current.displayName
              : fullName.trim(),
    );

    final users = await _users();
    final record = users[current.uid];
    if (record != null) {
      record['displayName'] = updated.displayName;
      await _saveUsers(users);
    }
    await _setSession(updated);
    return updated;
  }

  /// Clears the local session. Account data stays on the device.
  Future<void> signOut() async {
    await init();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _currentUser = null;
    _controller.add(null);
  }

  /// Password recovery is not available offline: there is no mail channel to
  /// send a reset link through. The UI surfaces [AuthException.message].
  Future<void> sendPasswordResetEmail(String email) async {
    await init();
    final normalized = email.trim().toLowerCase();
    if (await _findByEmail(normalized) == null) {
      throw const AuthException(
        'user-not-found',
        'No account found for that email.',
      );
    }
    throw const AuthException(
      'reset-not-supported',
      'Password recovery needs a mail service. In this offline build, '
      'create a new account instead.',
    );
  }

  // ── Storage helpers ────────────────────────────────────────────────────────

  Future<void> _setSession(AppUser user) async {
    await init();
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, user.uid);
    _controller.add(user);
  }

  Future<Map<String, dynamic>> _users() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  Future<Map<String, dynamic>?> _findByEmail(String email) async {
    for (final entry in (await _users()).values) {
      if (entry is Map<String, dynamic> && entry['email'] == email) {
        return entry;
      }
    }
    return null;
  }

  String _hash(String email, String password) =>
      sha256.convert(utf8.encode('$_salt|$email|$password')).toString();

  String _newUid() =>
      'u${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';
}
