import 'package:flutter/material.dart';

class AppTheme {
  // Seed colors
  static const Color _seedLight = Color(0xFF1E88E5); // blue
  static const Color _seedDark = Color(0xFF90CAF9); // light-blue for dark scheme accents

  // Light theme
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seedLight,
      brightness: Brightness.light,
      primary: _seedLight,
      secondary: const Color(0xFF00BFA5),
      background: const Color(0xFFF6F9FF),
      surface: Colors.white,
      error: const Color(0xFFB00020),
    ),
    scaffoldBackgroundColor: const Color(0xFFF6F9FF),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      iconTheme: IconThemeData(color: Colors.black87),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: _seedLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _seedLight,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF0F4FF),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: _seedLight),
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: _seedLight,
      unselectedItemColor: Colors.black54,
      elevation: 8,
    ),
    chipTheme: ChipThemeData.fromDefaults(
      secondaryColor: _seedLight,
      brightness: Brightness.light,
      primaryColor: _seedLight, labelStyle: const TextStyle(color: Colors.white),
    ),
  );

  // Dark theme
  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seedDark,
      brightness: Brightness.dark,
      primary: _seedDark,
      secondary: const Color(0xFF80CBC4),
      background: const Color(0xFF121212),
      surface: const Color(0xFF1E1E1E),
      error: const Color(0xFFCF6679),
      onPrimary: Colors.black,
    ),
    scaffoldBackgroundColor: const Color(0xFF0F1113),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Color(0xFF0F1113),
      foregroundColor: Colors.white,
      iconTheme: IconThemeData(color: Colors.white),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.black,
        backgroundColor: _seedDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _seedDark,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1B1B1D),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: _seedDark),
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: const Color(0xFF111315),
      selectedItemColor: _seedDark,
      unselectedItemColor: Colors.white70,
      elevation: 8,
    ),
    chipTheme: ChipThemeData.fromDefaults(
      secondaryColor: _seedDark,
      brightness: Brightness.dark,
      primaryColor: _seedDark, labelStyle: const TextStyle(color: Colors.black),
    ),
  );
}