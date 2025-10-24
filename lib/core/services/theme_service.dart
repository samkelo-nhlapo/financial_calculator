// lib/core/services/theme_service.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A service that manages the application's theme.
///
/// It allows loading, toggling, and persisting the theme mode using [SharedPreferences].
class ThemeService with ChangeNotifier {
  final SharedPreferences _prefs;
  static const _themeKey = 'theme_mode';

  /// Creates a new [ThemeService] with the given [SharedPreferences] instance.
  ThemeService(this._prefs);

  ThemeMode _themeMode = ThemeMode.system;

  /// The current theme mode of the application.
  ThemeMode get themeMode => _themeMode;

  /// Loads the saved theme mode from [SharedPreferences].
  ///
  /// Defaults to [ThemeMode.system] if no theme is saved.
  void loadTheme() {
    final themeIndex = _prefs.getInt(_themeKey) ?? ThemeMode.system.index;
    _themeMode = ThemeMode.values[themeIndex];
    notifyListeners();
  }

  /// Toggles the theme between light and dark mode and saves the new theme.
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _prefs.setInt(_themeKey, _themeMode.index);
    notifyListeners();
  }
}
