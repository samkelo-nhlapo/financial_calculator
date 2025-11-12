// lib/core/themes/app_themes.dart
import 'package:flutter/material.dart';

// Define reusable color palettes for better consistency and easier management.
class _AppColors {
  // Light Theme Palette
  // FIX: Moved the variable definition to its own line, separate from the comment.
  static const Color lightPrimary = Colors.deepPurple;
  static const Color lightBackground = Color(0xFFF5F5F7); // Softer than grey[100]
  static const Color lightSurface = Colors.white; // For Cards
  static const Color lightOnSurface = Color(0xFF1C1C1E); // Dark grey, not pure black
  static const Color lightOnSurfaceVariant = Colors.black54;

  // Dark Theme Palette
  static const Color darkPrimary = Colors.deepPurple;
  static const Color darkBackground = Color(0xFF121212); // Standard dark background
  static const Color darkSurface = Color(0xFF1E1E1E); // Cards slightly lighter
  static const Color darkOnSurface = Colors.white;
  static const Color darkOnSurfaceVariant = Colors.white70;
}


/// A class that holds the theme data for the application.
///
/// It provides both a light and a dark theme.
class AppThemes {
  /// A sophisticated and easy-on-the-eyes light theme.
  static final ThemeData lightTheme = ThemeData(
    fontFamily: 'Inter',
    useMaterial3: true,
    // Use the defined palette colors
    scaffoldBackgroundColor: _AppColors.lightBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _AppColors.lightPrimary,
      brightness: Brightness.light,
      // Override generated colors with our palette for full control
      //background: _AppColors.lightBackground,
      surface: _AppColors.lightSurface,
      onSurface: _AppColors.lightOnSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: _AppColors.lightBackground,
      elevation: 0,
      iconTheme: IconThemeData(color: _AppColors.lightOnSurface),
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.bold,
        color: _AppColors.lightOnSurface,
        fontSize: 20,
      ),
    ),
    // Add Card and ExpansionTile themes for a complete look
    // FIX: Use the older 'CardThemeData' class to match your SDK's expectation.
    cardTheme: CardThemeData(
      color: _AppColors.lightSurface,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      backgroundColor: _AppColors.lightSurface,
      collapsedBackgroundColor: _AppColors.lightSurface,
      iconColor: _AppColors.lightOnSurface,
      collapsedIconColor: _AppColors.lightOnSurfaceVariant,
      textColor: _AppColors.lightPrimary,
      collapsedTextColor: _AppColors.lightOnSurface,
    ),
  );

  /// A refined dark theme.
  static final ThemeData darkTheme = ThemeData(
    fontFamily: 'Inter',
    useMaterial3: true,
    // Use the defined palette colors
    scaffoldBackgroundColor: _AppColors.darkBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _AppColors.darkPrimary,
      brightness: Brightness.dark,
      // Override generated colors with our palette
      //background: _AppColors.darkBackground,
      surface: _AppColors.darkSurface,
      onSurface: _AppColors.darkOnSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: _AppColors.darkBackground,
      elevation: 0,
    ),
    // FIX: Use the older 'CardThemeData' class to match your SDK's expectation.
    cardTheme: CardThemeData(
      color: _AppColors.darkSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      backgroundColor: _AppColors.darkSurface,
      collapsedBackgroundColor: _AppColors.darkSurface,
      iconColor: _AppColors.darkOnSurface,
      collapsedIconColor: _AppColors.darkOnSurfaceVariant,
      textColor: _AppColors.darkPrimary,
      collapsedTextColor: _AppColors.darkOnSurface,
    ),
  );
}
