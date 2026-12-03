import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Visual system taken 1:1 from the CattleGuard pitch deck.
class CG {
  static const ink = Color(0xFF1A2218);
  static const muted = Color(0xFF5A6754);
  static const paper = Color(0xFFF3EFE6);
  static const cream = Color(0xFFEBE4D6);
  static const field = Color(0xFF2F4A32);
  static const fieldDeep = Color(0xFF1E3222);
  static const amber = Color(0xFFC47A2A);
  static const amberSoft = Color(0xFFE8C48A);
  static const line = Color(0x1F1A2218);
  static const white = Color(0xFFFAF8F3);
  static const canvas = Color(0xFF121812);

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: paper,
    );

    final colorScheme = ColorScheme.light(
      primary: field,
      onPrimary: white,
      primaryContainer: const Color(0xFF3D5C3A),
      onPrimaryContainer: white,
      secondary: amber,
      onSecondary: white,
      secondaryContainer: amberSoft.withValues(alpha: 0.35),
      onSecondaryContainer: fieldDeep,
      tertiary: amber,
      surface: paper,
      onSurface: ink,
      onSurfaceVariant: muted,
      outline: line,
      error: const Color(0xFFB42318),
      onError: white,
    );

    final manrope = GoogleFonts.manropeTextTheme(base.textTheme).apply(
      bodyColor: ink,
      displayColor: ink,
    );
    final fraunces = GoogleFonts.frauncesTextTheme(base.textTheme);

    return base.copyWith(
      colorScheme: colorScheme,
      textTheme: manrope.copyWith(
        displayLarge: fraunces.displayLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
          color: ink,
        ),
        displayMedium: fraunces.displayMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: ink,
        ),
        headlineLarge: fraunces.headlineLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: ink,
        ),
        headlineMedium: fraunces.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: ink,
        ),
        headlineSmall: fraunces.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: ink,
        ),
        titleLarge: fraunces.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: ink,
        ),
        titleMedium: manrope.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        bodyLarge: manrope.bodyLarge?.copyWith(
          height: 1.45,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: manrope.bodyMedium?.copyWith(
          height: 1.4,
          fontWeight: FontWeight.w500,
          color: muted,
        ),
        labelLarge: manrope.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: fieldDeep,
        foregroundColor: white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.fraunces(
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: white,
          letterSpacing: -0.3,
        ),
        iconTheme: const IconThemeData(color: white),
      ),
      cardTheme: CardThemeData(
        color: white.withValues(alpha: 0.72),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: line),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: field,
          foregroundColor: white,
          disabledBackgroundColor: field.withValues(alpha: 0.45),
          disabledForegroundColor: white.withValues(alpha: 0.8),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fieldDeep,
          side: const BorderSide(color: field, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: field,
          textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: field,
        foregroundColor: white,
        elevation: 2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white.withValues(alpha: 0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: field, width: 1.6),
        ),
        labelStyle: GoogleFonts.manrope(color: muted, fontWeight: FontWeight.w600),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cream,
        selectedColor: amberSoft.withValues(alpha: 0.55),
        labelStyle: GoogleFonts.manrope(fontWeight: FontWeight.w600, color: ink),
        side: const BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerColor: line,
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: amber),
    );
  }
}
