// auth_model.dart
// ChangeNotifier that wraps [AuthService] and exposes the signed-in user plus
// the auth operations to the widget tree.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/app_user.dart';
import '../services/auth_service.dart';

export '../../models/app_user.dart';
export '../services/auth_service.dart' show AuthException;

class AuthModel extends ChangeNotifier {
  AuthModel() {
    _currentUser = _authService.currentUser;
    _authSubscription = _authService.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  final AuthService _authService = AuthService.instance;
  StreamSubscription<AppUser?>? _authSubscription;
  AppUser? _currentUser;

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  /// The signed-in user, or `null` when signed out.
  AppUser? get currentUser => _currentUser ?? _authService.currentUser;

  /// Stream that emits whenever the session changes.
  Stream<AppUser?> get authStateChanges => _authService.authStateChanges;

  /// `true` when a user is currently signed in.
  bool get isSignedIn => currentUser != null;

  /// Signs in with [email] and [password].
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    await _authService.signInWithEmailAndPassword(email, password);
    notifyListeners();
  }

  /// Creates a local account and signs it in.
  Future<void> createUserWithEmailAndPassword(
    String email,
    String password,
    String fullName,
  ) async {
    await _authService.createUserWithEmailAndPassword(
      email,
      password,
      fullName,
    );
    notifyListeners();
  }

  /// Not available offline; throws [AuthException] with a readable message.
  Future<void> sendPasswordResetEmail(String email) async {
    await _authService.sendPasswordResetEmail(email);
  }

  /// Signs the current user out.
  Future<void> signOut() async {
    await _authService.signOut();
    notifyListeners();
  }

  /// Updates the stored profile fields.
  Future<void> updateProfile({String? fullName}) async {
    await _authService.updateProfile(fullName: fullName);
    notifyListeners();
  }
}
