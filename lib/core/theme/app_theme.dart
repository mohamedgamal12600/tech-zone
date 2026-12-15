// app_theme.dart
// TechZone visual identity: Sora for headings, Manrope for UI text, a mint
// accent on graphite (dark) or paper (light) surfaces.

import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const _heading = 'Sora';
  static const _body = 'Manrope';
  static const _fallback = <String>['IBMPlexSansArabic'];

  /// Light "Paper" theme, the app default.
  ///
  /// Call [AppColors.use] with the matching palette before building the app so
  /// widgets that read colours directly follow the active mode.
  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  /// Dark "Graphite" theme.
  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: _body,
    );

    final textTheme = _textTheme(palette);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: palette.accent,
      onPrimary: palette.onAccent,
      secondary: palette.secondary,
      onSecondary: Colors.white,
      surface: palette.surface,
      onSurface: palette.textPrimary,
      error: palette.danger,
      onError: Colors.white,
      outline: palette.outline,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: palette.textPrimary, size: 22),
      splashFactory: InkSparkle.splashFactory,

      appBarTheme: AppBarTheme(
        backgroundColor: palette.surface,
        foregroundColor: palette.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        toolbarHeight: 60,
        shape: Border(bottom: BorderSide(color: palette.outline, width: 1)),
        titleTextStyle: TextStyle(
          fontFamily: _heading,
          fontFamilyFallback: _fallback,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: palette.textPrimary,
        ),
        iconTheme: IconThemeData(color: palette.textPrimary),
      ),

      cardTheme: CardThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: palette.outline),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceAlt,
        hintStyle: TextStyle(
          fontFamily: _body,
          fontFamilyFallback: _fallback,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: palette.textMuted,
        ),
        labelStyle: TextStyle(color: palette.textSecondary, fontSize: 13),
        prefixIconColor: palette.textSecondary,
        suffixIconColor: palette.textSecondary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: BorderSide(color: palette.accent, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: BorderSide(color: palette.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: BorderSide(color: palette.danger, width: 1.4),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.onAccent,
          disabledBackgroundColor: palette.accentSoft,
          disabledForegroundColor: palette.textMuted,
          elevation: 0,
          minimumSize: const Size(120, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.field),
          ),
          textStyle: TextStyle(
            fontFamily: _heading,
            fontFamilyFallback: _fallback,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.textPrimary,
          side: BorderSide(color: palette.outline),
          minimumSize: const Size(120, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.field),
          ),
          textStyle: TextStyle(
            fontFamily: _heading,
            fontFamilyFallback: _fallback,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.accent,
          textStyle: TextStyle(
            fontFamily: _body,
            fontFamilyFallback: _fallback,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: palette.surfaceAlt,
        selectedColor: palette.accentSoft,
        side: BorderSide.none,
        showCheckmark: false,
        labelStyle: TextStyle(
          fontFamily: _body,
          fontFamilyFallback: _fallback,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: palette.textSecondary,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: _body,
          fontFamilyFallback: _fallback,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: palette.accent,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? palette.onAccent
                  : palette.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? palette.accent
                  : palette.surfaceAlt,
        ),
        trackOutlineColor: WidgetStatePropertyAll(palette.outline),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: palette.outline),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),

      dividerTheme: DividerThemeData(
        color: palette.outline,
        thickness: 1,
        space: 1,
      ),

      listTileTheme: ListTileThemeData(
        iconColor: palette.textPrimary,
        textColor: palette.textPrimary,
        titleTextStyle: textTheme.titleMedium,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.ink,
        // The bar is always dark, so the text has to be light in both modes.
        contentTextStyle: TextStyle(
          fontFamily: _body,
          fontFamilyFallback: _fallback,
          fontSize: 13,
          color: const Color(0xFFF4F7F6),
        ),
        behavior: SnackBarBehavior.floating,
        // Keep the bar clear of the floating bottom navigation.
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.accent,
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }

  static TextTheme _textTheme(AppPalette palette) {
    TextStyle heading(
      double size,
      FontWeight weight, {
      double? letterSpacing,
      double height = 1.2,
    }) => TextStyle(
      fontFamily: _heading,
      fontFamilyFallback: _fallback,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letterSpacing ?? -0.4,
      height: height,
      color: palette.textPrimary,
    );

    TextStyle body(
      double size,
      FontWeight weight, {
      Color? color,
      double height = 1.45,
      double? letterSpacing,
    }) => TextStyle(
      fontFamily: _body,
      fontFamilyFallback: _fallback,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? palette.textSecondary,
    );

    return TextTheme(
      displaySmall: heading(30, FontWeight.w700, letterSpacing: -0.8),
      headlineMedium: heading(26, FontWeight.w700, letterSpacing: -0.6),
      headlineSmall: heading(22, FontWeight.w600),
      titleLarge: heading(20, FontWeight.w600),
      titleMedium: body(15, FontWeight.w700, color: palette.textPrimary),
      titleSmall: body(13, FontWeight.w600, color: palette.textPrimary),
      bodyLarge: body(14, FontWeight.w400, color: palette.textPrimary),
      bodyMedium: body(13, FontWeight.w400),
      bodySmall: body(12, FontWeight.w400, color: palette.textMuted),
      labelLarge: body(13, FontWeight.w600, color: palette.textPrimary),
      labelMedium: body(11, FontWeight.w600, letterSpacing: 0.6),
      labelSmall: body(
        11,
        FontWeight.w600,
        color: palette.textSecondary,
        letterSpacing: 0.3,
      ),
    );
  }
}
