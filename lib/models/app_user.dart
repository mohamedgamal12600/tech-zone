// app_user.dart
// The signed-in user for the local (offline) auth layer.
//
// It deliberately mirrors the handful of fields the UI needs from a remote
// auth provider (`uid`, `email`, `displayName`, `metadata.creationTime`) so the
// screens can stay unchanged when the backend is swapped.

import 'dart:convert';

/// Minimal user metadata, kept for API parity with hosted auth providers.
class AppUserMetadata {
  const AppUserMetadata({this.creationTime});

  /// When the account was created locally.
  final DateTime? creationTime;
}

/// A user stored on the device.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    required this.createdAt,
  });

  final String uid;
  final String email;
  final String? displayName;
  final DateTime createdAt;

  AppUserMetadata get metadata => AppUserMetadata(creationTime: createdAt);

  AppUser copyWith({String? displayName}) => AppUser(
    uid: uid,
    email: email,
    displayName: displayName ?? this.displayName,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'createdAt': createdAt.toIso8601String(),
  };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    uid: map['uid'] as String? ?? '',
    email: map['email'] as String? ?? '',
    displayName: map['displayName'] as String?,
    createdAt:
        DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
  );

  /// Serialises the user for [SharedPreferences].
  String encode() => jsonEncode(toMap());

  /// Returns `null` when [raw] is not a valid encoded user.
  static AppUser? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return AppUser.fromMap(decoded);
    } catch (_) {
      return null;
    }
  }
}
