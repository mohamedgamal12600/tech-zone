// settings_model.dart
// App-wide preferences: theme mode, language and in-app notifications.
// Every change is written to [SharedPreferences] immediately, so preferences
// survive restarts and no external service is involved.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported UI languages.
enum AppLanguage {
  english('en', 'English'),
  arabic('ar', 'العربية');

  const AppLanguage(this.code, this.label);

  final String code;
  final String label;

  Locale get locale => Locale(code);

  static AppLanguage fromCode(String? code) => AppLanguage.values.firstWhere(
    (l) => l.code == code,
    orElse: () => AppLanguage.english,
  );
}

/// ChangeNotifier holding the user's preferences.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs) {
    _darkMode = _prefs.getBool(_darkKey) ?? false;
    _notifications = _prefs.getBool(_notificationsKey) ?? true;
    _language = AppLanguage.fromCode(_prefs.getString(_languageKey));
  }

  static const _darkKey = 'tz.settings.darkMode';
  static const _notificationsKey = 'tz.settings.notifications';
  static const _languageKey = 'tz.settings.language';

  final SharedPreferences _prefs;

  late bool _darkMode;
  late bool _notifications;
  late AppLanguage _language;

  bool get isDarkMode => _darkMode;
  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  bool get notificationsEnabled => _notifications;

  AppLanguage get language => _language;
  Locale get locale => _language.locale;

  Future<void> setDarkMode(bool value) async {
    if (_darkMode == value) return;
    _darkMode = value;
    notifyListeners();
    await _prefs.setBool(_darkKey, value);
  }

  Future<void> setNotifications(bool value) async {
    if (_notifications == value) return;
    _notifications = value;
    notifyListeners();
    await _prefs.setBool(_notificationsKey, value);
  }

  Future<void> setLanguage(AppLanguage value) async {
    if (_language == value) return;
    _language = value;
    notifyListeners();
    await _prefs.setString(_languageKey, value.code);
  }
}
