import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A service that manages the app's theme.
///
/// It uses [ChangeNotifier] to notify listeners when the theme changes,
/// and [SharedPreferences] to persist the user's theme choice.
class ThemeService extends ChangeNotifier {
  final SharedPreferences _prefs;
  static const _themeKey = 'theme';

  ThemeService(this._prefs);

  // Private variable to hold the current theme mode
  ThemeMode _themeMode = ThemeMode.system;

  // Public getter to access the current theme mode
  ThemeMode get themeMode => _themeMode;

  /// Loads the saved theme from SharedPreferences.
  /// If no theme is saved, it defaults to ThemeMode.system.
  Future<void> loadTheme() async {
    final savedTheme = _prefs.getString(_themeKey);

    if (savedTheme == 'light') {
      _themeMode = ThemeMode.light;
    } else if (savedTheme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      // Defaults to system theme if the value is null or invalid
      _themeMode = ThemeMode.system;
    }

    // Notify listeners after loading the theme, in case the UI needs to update
    notifyListeners();
  }

  /// Sets the new theme mode, persists it to storage, and notifies listeners.
  Future<void> setTheme(ThemeMode themeMode) async {
    // If the theme is already the same, do nothing.
    if (themeMode == _themeMode) {
      return;
    }

    _themeMode = themeMode;

    // Persist the choice
    await _saveTheme(themeMode);

    // Notify the rest of the app that the theme has changed
    notifyListeners();
  }

  /// Private helper method to save the theme string to SharedPreferences.
  Future<void> _saveTheme(ThemeMode themeMode) async {
    String themeString;
    switch (themeMode) {
      case ThemeMode.light:
        themeString = 'light';
        break;
      case ThemeMode.dark:
        themeString = 'dark';
        break;
      case ThemeMode.system:
      // We can save 'system' or remove the key to default to system
        themeString = 'system';
        break;
    }
    await _prefs.setString(_themeKey, themeString);
  }
}
