// lib/core/themes/app_themes.dart
import 'package:flutter/material.dart';

/// A class that holds the theme data for the application.
///
/// It provides both a light and a dark theme.
class AppThemes {
  /// The light theme for the application.
  static final ThemeData lightTheme = ThemeData(
    fontFamily: 'Inter',
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: Colors.grey[100],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.grey[100],
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.black87),
      titleTextStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.black87,
        fontSize: 20,
      ),
    ),
  );

  /// The dark theme for the application.
  static final ThemeData darkTheme = ThemeData(
    fontFamily: 'Inter',
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: Colors.grey[900],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.grey[900],
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.grey[850],
    ),
    expansionTileTheme: ExpansionTileThemeData(
      backgroundColor: Colors.grey[850],
      collapsedBackgroundColor: Colors.grey[850],
      iconColor: Colors.white,
      collapsedIconColor: Colors.white70,
    ),
  );
}
