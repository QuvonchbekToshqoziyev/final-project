import 'package:flutter/material.dart';

/// Material 3 light and dark themes inspired by Team KIWI's midterm deck.
class AppTheme {
  AppTheme._();

  static const Color navyPrimary = Color(0xFF121F3D);
  static const Color skyAccent = Color(0xFF4C7DF0);
  static const Color warmSurface = Color(0xFFF7F6F2);
  static const Color emeraldSuccess = Color(0xFF1F9D68);
  static const Color amberWarning = Color(0xFFD97706);
  static const Color crimsonDanger = Color(0xFFDC2626);
  static const Color indigoSoft = Color(0xFF6366F1);
  static const Color tealAccent = Color(0xFF0D9488);

  /// Returns a cohesive accent color for each university department.
  static Color departmentColor(String department) {
    switch (department) {
      case 'Software Engineering':
        return skyAccent;
      case 'Computer Science':
        return indigoSoft;
      case 'AI & Data Science':
        return tealAccent;
      default:
        return navyPrimary;
    }
  }

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: skyAccent,
      primary: navyPrimary,
      secondary: skyAccent,
      surface: warmSurface,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: warmSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: navyPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: skyAccent, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: navyPrimary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: skyAccent,
      primary: const Color(0xFF8AB4F8),
      secondary: skyAccent,
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
