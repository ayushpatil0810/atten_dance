import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Minimalist Light Palette ──────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF5F6F7); // Very light gray
  static const Color lightCardColor = Color(0xFFFFFFFF); // Clean white
  static const Color lightCardBorder = Color(0xFFE9ECEF); // Very subtle border
  
  static const Color lightPrimaryAccent = Color(0xFF212529); // Dark Charcoal/Black
  static const Color lightSecondaryAccent = Color(0xFF495057); // Muted dark
  
  static const Color lightTextPrimary = Color(0xFF212529); // Main text
  static const Color lightTextSecondary = Color(0xFF6C757D); // Subtitles

  // ── Minimalist Dark Palette (Inverted) ──────────────────────────────────
  static const Color darkBackground = Color(0xFF121212); // Deep dark
  static const Color darkCardColor = Color(0xFF1E1E1E); // Elevated dark
  static const Color darkCardBorder = Color(0xFF2C2C2C); 
  
  static const Color darkPrimaryAccent = Color(0xFFF8F9FA); // Off-white accent
  static const Color darkSecondaryAccent = Color(0xFFCED4DA); 
  
  static const Color darkTextPrimary = Color(0xFFF8F9FA); 
  static const Color darkTextSecondary = Color(0xFFADB5BD); 

  // ── Status colors (Muted & Professional) ───────────────────────────────
  static const Color safeColor    = Color(0xFF2B8A3E); // Muted Forest Green
  static const Color warningColor = Color(0xFFE67700); // Muted Amber/Orange
  static const Color dangerColor  = Color(0xFFC92A2A); // Muted Red
  static const Color thinIceColor = Color(0xFFE67700); 

  // Aliases for compatibility with existing code (defaulting to Light Mode colors)
  static const Color background = lightBackground;
  static const Color cardColor = lightCardColor;
  static const Color cardBorder = lightCardBorder;
  static const Color primaryAccent = lightPrimaryAccent;
  static const Color secondaryAccent = lightSecondaryAccent;
  static const Color textPrimary = lightTextPrimary;
  static const Color textSecondary = lightTextSecondary;
  static const Color lightCard = lightCardColor;
  static const Color lightTextSecond = lightTextSecondary;

  static TextTheme _buildTextTheme(TextTheme base, Color color) {
    // We use instrumentSans. If it's missing from older google_fonts packages, we fallback to Inter.
    // Try catching it via dynamic, but in dart we just use the method.
    return GoogleFonts.instrumentSansTextTheme(base).copyWith(
      displayLarge: GoogleFonts.instrumentSans(
        color: color,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.5,
        height: 1.1,
      ),
      displayMedium: GoogleFonts.instrumentSans(
        color: color,
        fontWeight: FontWeight.bold,
        letterSpacing: -1.0,
        height: 1.15,
      ),
      displaySmall: GoogleFonts.instrumentSans(
        color: color,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
        height: 1.2,
      ),
      titleLarge: GoogleFonts.instrumentSans(
        color: color,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.2,
      ),
      titleMedium: GoogleFonts.instrumentSans(
        color: color,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.3,
      ),
      bodyLarge: GoogleFonts.instrumentSans(
        color: color,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.instrumentSans(
        color: color,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.2,
        height: 1.5,
      ),
      labelLarge: GoogleFonts.instrumentSans(
        color: color,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }

  // ── Light Theme (Minimalist) ──────────────────────────────────────────────
  static ThemeData get lightTheme {
    final base = ThemeData.light();
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      colorScheme: const ColorScheme.light(
        primary: lightPrimaryAccent,
        secondary: lightSecondaryAccent,
        surface: lightCardColor,
        error: dangerColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: lightTextPrimary),
        titleTextStyle: GoogleFonts.instrumentSans(
          color: lightTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: lightCardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: lightCardBorder, width: 1),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: lightPrimaryAccent,
        inactiveTrackColor: lightCardBorder,
        thumbColor: lightPrimaryAccent,
        overlayColor: lightPrimaryAccent.withValues(alpha: 0.1),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lightPrimaryAccent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32), // More rounded for buttons
          ),
          textStyle: GoogleFonts.instrumentSans(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      textTheme: _buildTextTheme(base.textTheme, lightTextPrimary).copyWith(
        bodyMedium: GoogleFonts.instrumentSans(
          color: lightTextSecondary,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.2,
          height: 1.5,
        ),
      ),
      useMaterial3: true,
    );
  }

  // ── Dark Theme (Minimalist Inverted) ──────────────────────────────────────
  static ThemeData get darkTheme {
    final base = ThemeData.dark();
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: darkPrimaryAccent,
        secondary: darkSecondaryAccent,
        surface: darkCardColor,
        error: dangerColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: darkTextPrimary),
        titleTextStyle: GoogleFonts.instrumentSans(
          color: darkTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkCardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: darkCardBorder, width: 1),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: darkPrimaryAccent,
        inactiveTrackColor: darkCardBorder,
        thumbColor: darkPrimaryAccent,
        overlayColor: darkPrimaryAccent.withValues(alpha: 0.1),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkPrimaryAccent,
          foregroundColor: darkBackground,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          textStyle: GoogleFonts.instrumentSans(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      textTheme: _buildTextTheme(base.textTheme, darkTextPrimary).copyWith(
        bodyMedium: GoogleFonts.instrumentSans(
          color: darkTextSecondary,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.2,
          height: 1.5,
        ),
      ),
      useMaterial3: true,
    );
  }
}
