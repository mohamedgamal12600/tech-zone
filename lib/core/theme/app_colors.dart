// app_colors.dart
// TechZone brand palette.
//
// A single [AppPalette] instance is active at a time; [AppColors] proxies the
// active palette so widgets can keep using `AppColors.surface` style constants
// while the app switches between the light and dark palettes at runtime.
// [AppTheme] calls [AppColors.use] before a theme is built.

import 'package:flutter/material.dart';

/// One complete set of brand colours.
@immutable
class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.secondary,
    required this.danger,
    required this.success,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.outline,
    required this.imageTile,
  });

  /// Screen background.
  final Color background;

  /// Cards, sheets, input fields.
  final Color surface;

  /// Slightly stronger surface for nested blocks and chips.
  final Color surfaceAlt;

  /// Deepest surface: bottom bar, splash, text on the accent colour.
  final Color ink;

  /// Primary brand colour, used for calls to action.
  final Color accent;

  /// Tinted accent for badges and selected states.
  final Color accentSoft;

  /// Content colour drawn on top of [accent].
  final Color onAccent;

  /// Supporting brand colour for highlights.
  final Color secondary;

  final Color danger;
  final Color success;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  /// Hairlines and card borders.
  final Color outline;

  /// Neutral backdrop used behind product photography.
  final Color imageTile;

  /// Dark "Graphite" palette (the app's dark mode).
  static const dark = AppPalette(
    background: Color(0xFF0B1015),
    surface: Color(0xFF151C24),
    surfaceAlt: Color(0xFF1E2731),
    ink: Color(0xFF06090C),
    accent: Color(0xFF3BD9B4),
    accentSoft: Color(0x263BD9B4),
    onAccent: Color(0xFF04231C),
    secondary: Color(0xFF8B93FF),
    danger: Color(0xFFFF6B6B),
    success: Color(0xFF4CD97B),
    textPrimary: Color(0xFFF3F7F8),
    textSecondary: Color(0xFF9AAAB6),
    textMuted: Color(0xFF6A7A86),
    outline: Color(0x1FFFFFFF),
    imageTile: Color(0xFFEFF3F6),
  );

  /// Light "Paper" palette (the app's default mode).
  static const light = AppPalette(
    background: Color(0xFFF3F6F8),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFE9EEF2),
    ink: Color(0xFF0B1015),
    accent: Color(0xFF0F9D85),
    accentSoft: Color(0x1A0F9D85),
    onAccent: Color(0xFFFFFFFF),
    secondary: Color(0xFF5B62E8),
    danger: Color(0xFFD1443F),
    success: Color(0xFF1E9E52),
    textPrimary: Color(0xFF101820),
    textSecondary: Color(0xFF5B6B77),
    textMuted: Color(0xFF87949E),
    outline: Color(0xFFDDE4E9),
    imageTile: Color(0xFFF0F3F6),
  );
}

/// Proxy for the palette that is currently active.
class AppColors {
  AppColors._();

  static AppPalette _palette = AppPalette.light;

  /// The palette in use right now.
  static AppPalette get palette => _palette;

  /// Activates [palette] for subsequent builds.
  static void use(AppPalette palette) => _palette = palette;

  static Color get background => _palette.background;
  static Color get surface => _palette.surface;
  static Color get surfaceAlt => _palette.surfaceAlt;
  static Color get ink => _palette.ink;

  /// Kept for the older widget code: the deepest surface of the palette.
  static Color get surfaceDark => _palette.ink;

  static Color get accent => _palette.accent;
  static Color get accentSoft => _palette.accentSoft;
  static Color get onAccent => _palette.onAccent;
  static Color get secondary => _palette.secondary;

  /// Legacy name of [secondary].
  static Color get pink => _palette.secondary;

  static Color get danger => _palette.danger;
  static Color get success => _palette.success;

  static Color get textPrimary => _palette.textPrimary;
  static Color get textSecondary => _palette.textSecondary;
  static Color get textMuted => _palette.textMuted;

  static Color get outline => _palette.outline;
  static Color get imageTile => _palette.imageTile;
}

/// Corner radii used across the app.
class AppRadius {
  AppRadius._();

  static const double field = 14;
  static const double card = 22;
  static const double pill = 255;
}
