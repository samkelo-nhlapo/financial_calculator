// This file is where we define all the colors and theme settings for our app.
// Having this all in one place makes it super easy to keep our app's look and feel consistent.
import 'package:flutter/material.dart';

// This is a private class, which means it can only be used inside this file.
// It's just a neat way to organize all of our app's colors.
class _AppColors {
  // --- Light Theme Colors ---
  static const Color lightPrimary = Color(0xFF2563EB);
  static const Color lightSecondary = Color(0xFF06B6D4);
  static const Color lightBackground = Color(0xFFF3F6FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceTint = Color(0xFFE7F4FF);
  static const Color lightOnSurface = Color(0xFF0F172A);
  static const Color lightOnSurfaceVariant = Color(0xFF475569);

  // --- Dark Theme Colors ---
  static const Color darkPrimary = Color(0xFF60A5FA);
  static const Color darkSecondary = Color(0xFF2DD4BF);
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF141B2D);
  static const Color darkSurfaceTint = Color(0xFF1E293B);
  static const Color darkOnSurface = Color(0xFFE2E8F0);
  static const Color darkOnSurfaceVariant = Color(0xFF94A3B8);
}

// This class holds our two main themes: one for light mode and one for dark mode.
class AppThemes {
  // --- Light Theme Definition ---
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true, // We're using the latest Material Design version.
    scaffoldBackgroundColor: _AppColors.lightBackground,
    fontFamily: 'NotoSans',
    colorScheme: ColorScheme.fromSeed(
      seedColor: _AppColors.lightPrimary,
      secondary: _AppColors.lightSecondary,
      brightness: Brightness.light,
      surface: _AppColors.lightSurface,
      surfaceTint: _AppColors.lightSurfaceTint,
      onSurface: _AppColors.lightOnSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0, // No shadow under the app bar.
      iconTheme: IconThemeData(color: _AppColors.lightOnSurface),
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: _AppColors.lightOnSurface,
        fontSize: 20,
      ),
    ),
    cardTheme: CardThemeData(
      color: _AppColors.lightSurface.withValues(alpha: 0.75),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.6), width: 1),
      ),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      backgroundColor: _AppColors.lightSurface,
      collapsedBackgroundColor: _AppColors.lightSurface,
      iconColor: _AppColors.lightOnSurface,
      collapsedIconColor: _AppColors.lightOnSurfaceVariant,
      textColor: _AppColors.lightOnSurface,
      collapsedTextColor: _AppColors.lightOnSurface,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _AppColors.lightSurface.withValues(alpha: 0.92),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: _AppColors.lightSurface.withValues(alpha: 0.92),
      contentTextStyle: const TextStyle(color: _AppColors.lightOnSurface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: _AppColors.lightSurface.withValues(alpha: 0.88),
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.55)),
      ),
      textStyle: const TextStyle(color: _AppColors.lightOnSurface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _AppColors.lightSurface.withValues(alpha: 0.7),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.6)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.6)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide:
            const BorderSide(color: _AppColors.lightPrimary, width: 1.5),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: _AppColors.lightSurface.withValues(alpha: 0.9),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
  );

  // --- Dark Theme Definition ---
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: _AppColors.darkBackground,
    fontFamily: 'NotoSans',
    colorScheme: ColorScheme.fromSeed(
      seedColor: _AppColors.darkPrimary,
      secondary: _AppColors.darkSecondary,
      brightness: Brightness.dark,
      surface: _AppColors.darkSurface,
      surfaceTint: _AppColors.darkSurfaceTint,
      onSurface: _AppColors.darkOnSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: _AppColors.darkSurface.withValues(alpha: 0.6),
      elevation: 0, // No elevation for cards in dark mode.
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      backgroundColor: _AppColors.darkSurface,
      collapsedBackgroundColor: _AppColors.darkSurface,
      iconColor: _AppColors.darkOnSurface,
      collapsedIconColor: _AppColors.darkOnSurfaceVariant,
      textColor: _AppColors.darkOnSurface,
      collapsedTextColor: _AppColors.darkOnSurface,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _AppColors.darkSurface.withValues(alpha: 0.85),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: _AppColors.darkSurface.withValues(alpha: 0.85),
      contentTextStyle: const TextStyle(color: _AppColors.darkOnSurface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: _AppColors.darkSurface.withValues(alpha: 0.8),
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
      ),
      textStyle: const TextStyle(color: _AppColors.darkOnSurface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _AppColors.darkSurface.withValues(alpha: 0.6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _AppColors.darkPrimary, width: 1.5),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: _AppColors.darkSurface.withValues(alpha: 0.85),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
  );
}
