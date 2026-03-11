// This file is where we define all the colors and theme settings for our app.
// Having this all in one place makes it super easy to keep our app's look and feel consistent.
import 'package:flutter/material.dart';

// This is a private class, which means it can only be used inside this file.
// It's just a neat way to organize all of our app's colors.
class _AppColors {
  // --- Light Theme Colors ---
  static const Color lightPrimary =
      Colors.deepPurple; // Our main brand color in light mode.
  static const Color lightBackground =
      Color(0xFFF5F5F7); // The background for most screens.
  static const Color lightSurface =
      Colors.white; // The color of cards and other surfaces.
  static const Color lightOnSurface =
      Color(0xFF1C1C1E); // Text color on top of surfaces.
  static const Color lightOnSurfaceVariant =
      Colors.black54; // A less prominent text color.

  // --- Dark Theme Colors ---
  static const Color darkPrimary =
      Colors.deepPurple; // Our main brand color in dark mode.
  static const Color darkBackground =
      Color(0xFF121212); // The background for most screens in dark mode.
  static const Color darkSurface =
      Color(0xFF1E1E1E); // The color of cards and other surfaces in dark mode.
  static const Color darkOnSurface =
      Colors.white; // Text color on top of dark surfaces.
  static const Color darkOnSurfaceVariant =
      Colors.white70; // A less prominent text color for dark mode.
}

// This class holds our two main themes: one for light mode and one for dark mode.
class AppThemes {
  // --- Light Theme Definition ---
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true, // We're using the latest Material Design version.
    scaffoldBackgroundColor: _AppColors
        .lightBackground, // Sets the background color for all screens.
    colorScheme: ColorScheme.fromSeed(
      seedColor: _AppColors
          .lightPrimary, // The color that inspires the whole color scheme.
      brightness:
          Brightness.light, // This tells Flutter that this is a light theme.
      surface: _AppColors
          .lightSurface, // The color for widgets like Card and BottomSheet.
      onSurface: _AppColors
          .lightOnSurface, // The color for text and icons on top of surface-colored widgets.
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: _AppColors.lightBackground,
      elevation: 0, // No shadow under the app bar.
      iconTheme: IconThemeData(color: _AppColors.lightOnSurface),
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.bold,
        color: _AppColors.lightOnSurface,
        fontSize: 20,
      ),
    ),
    cardTheme: CardThemeData(
      color: _AppColors.lightSurface,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: Colors.grey.shade300,
            width: 1), // A subtle border for cards.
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

  // --- Dark Theme Definition ---
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: _AppColors.darkBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _AppColors.darkPrimary,
      brightness:
          Brightness.dark, // This tells Flutter that this is a dark theme.
      surface: _AppColors.darkSurface,
      onSurface: _AppColors.darkOnSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: _AppColors.darkBackground,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: _AppColors.darkSurface,
      elevation: 0, // No elevation for cards in dark mode.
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
