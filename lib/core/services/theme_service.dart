import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A service responsible for managing and persisting the application's theme.
///
/// It uses [ChangeNotifier] to allow other parts of the app to listen for theme changes
/// and [SharedPreferences] to save the user's theme preference across app launches.
class ThemeService extends ChangeNotifier {
  final SharedPreferences _prefs;
  static const String _themeKey = 'theme';

  ThemeService(this._prefs);

  ThemeMode _themeMode = ThemeMode.system;

  /// Returns the current [ThemeMode].
  ThemeMode get themeMode => _themeMode;

  /// Loads the user's saved theme from [SharedPreferences].
  ///
  /// If no theme is found, it defaults to [ThemeMode.system].
  Future<void> loadTheme() async {
    final String? savedTheme = _prefs.getString(_themeKey);

    if (savedTheme == 'light') {
      _themeMode = ThemeMode.light;
    } else if (savedTheme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }

    // No need to call notifyListeners() here since this is called before runApp().
  }

  /// Updates the application's theme and persists the new choice.
  ///
  /// Notifies listeners of the change.
  Future<void> setTheme(ThemeMode themeMode) async {
    if (themeMode == _themeMode) {
      return;
    }

    _themeMode = themeMode;

    await _saveTheme(themeMode);

    notifyListeners();
  }

  /// Saves the selected [ThemeMode] to [SharedPreferences].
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
        themeString = 'system';
        break;
    }
    await _prefs.setString(_themeKey, themeString);
  }
}
