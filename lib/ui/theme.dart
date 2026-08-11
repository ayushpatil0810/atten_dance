import 'package:flutter/material.dart';

class AppTheme {
  // ── Dark palette (Apple iOS System Colors) ──────────────────────────────
  static const Color background     = Color(0xFF000000); // OLED True Black
  static const Color cardColor      = Color(0xFF1C1C1E); // Grouped Secondary Fill
  static const Color cardBorder     = Color(0xFF2C2C2E);
  static const Color primaryAccent  = Color(0xFF0A84FF); // System Blue
  static const Color textPrimary    = Color(0xFFFFFFFF);
  static const Color textSecondary  = Color(0xFF8E8E93); // System Gray

  // ── Light palette ───────────────────────────────────────────────────────
  static const Color lightBackground  = Color(0xFFF2F2F7); // Grouped Secondary Light
  static const Color lightCard        = Color(0xFFFFFFFF);
  static const Color lightCardBorder  = Color(0xFFE5E5EA);
  static const Color lightTextPrimary = Color(0xFF000000);
  static const Color lightTextSecond  = Color(0xFF6C6C70);

  // ── Status colors (Apple System Colors) ──────────────────────────────────
  static const Color safeColor    = Color(0xFF30D158); // System Green
  static const Color warningColor = Color(0xFFFF9F0A); // System Orange
  static const Color dangerColor  = Color(0xFFFF453A); // System Red
  static const Color thinIceColor = Color(0xFFFF9F0A);

  // ── Dark Theme (Apple SF Typography Rules) ─────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primaryAccent,
        surface: cardColor,
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: primaryAccent,
        thumbColor: primaryAccent,
        overlayColor: Color(0x330A84FF),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: -1.2,
          height: 1.05,
        ),
        displayMedium: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.8,
          height: 1.1,
        ),
        displaySmall: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
          height: 1.15,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          height: 1.2,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          height: 1.25,
        ),
        bodyLarge: TextStyle(
          color: textPrimary,
          letterSpacing: 0.0,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          color: textSecondary,
          letterSpacing: 0.1,
          height: 1.45,
        ),
      ),
      useMaterial3: true,
    );
  }

  // ── Light Theme (Apple SF Typography Rules) ────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      colorScheme: const ColorScheme.light(
        primary: primaryAccent,
        surface: lightCard,
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: primaryAccent,
        thumbColor: primaryAccent,
        overlayColor: Color(0x330A84FF),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: lightTextPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: -1.2,
          height: 1.05,
        ),
        displayMedium: TextStyle(
          color: lightTextPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.8,
          height: 1.1,
        ),
        displaySmall: TextStyle(
          color: lightTextPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
          height: 1.15,
        ),
        titleLarge: TextStyle(
          color: lightTextPrimary,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          height: 1.2,
        ),
        titleMedium: TextStyle(
          color: lightTextPrimary,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          height: 1.25,
        ),
        bodyLarge: TextStyle(
          color: lightTextPrimary,
          letterSpacing: 0.0,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          color: lightTextSecond,
          letterSpacing: 0.1,
          height: 1.45,
        ),
      ),
      useMaterial3: true,
    );
  }
}
