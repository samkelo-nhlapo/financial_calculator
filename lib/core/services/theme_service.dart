// This service is all about managing the app's theme (light mode, dark mode, or system default).
// It's a `ChangeNotifier`, which means it can tell other parts of the app when the theme has changed.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends ChangeNotifier {
  // We use SharedPreferences to save the user's theme choice so it's remembered next time they open the app.
  final SharedPreferences _prefs;
  // This is the key we use to save the theme preference in SharedPreferences.
  static const String _themeKey = 'theme';

  ThemeService(this._prefs);

  // This holds the current theme. It starts with the system default.
  ThemeMode _themeMode = ThemeMode.system;

  // This is a "getter" that lets other parts of the app read the current theme mode.
  ThemeMode get themeMode => _themeMode;

  // Call this when the app starts to load the user's saved theme preference.
  Future<void> loadTheme() async {
    // We get the saved theme string from storage. It might be null if it's the first time.
    final String? savedTheme = _prefs.getString(_themeKey);

    // Based on the string we loaded, we set the correct ThemeMode.
    if (savedTheme == 'light') {
      _themeMode = ThemeMode.light;
    } else if (savedTheme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      // If there's no saved theme, or it's 'system', we'll just use the system's theme.
      _themeMode = ThemeMode.system;
    }

    // We don't need to call notifyListeners() here because this is usually called
    // before the main app UI is built.
  }

  // Call this method when the user picks a new theme from the settings.
  Future<void> setTheme(ThemeMode themeMode) async {
    // If the new theme is the same as the old one, we don't need to do anything.
    if (themeMode == _themeMode) {
      return;
    }

    // Update the current theme.
    _themeMode = themeMode;

    // Save the new choice to the device.
    await _saveTheme(themeMode);

    // This is the important part! It tells any widgets that are listening
    // to this service that they need to rebuild with the new theme.
    notifyListeners();
  }

  // A private helper method to save the theme setting to the device.
  Future<void> _saveTheme(ThemeMode themeMode) async {
    String themeString;
    // We convert the ThemeMode enum into a simple string that we can save.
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
    // And here we save it to SharedPreferences.
    await _prefs.setString(_themeKey, themeString);
  }
}
