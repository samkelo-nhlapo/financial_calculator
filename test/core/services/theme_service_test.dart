import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:financial_calculator/core/services/theme_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeService Unit Tests', () {
    late ThemeService themeService;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});

      prefs = await SharedPreferences.getInstance();

      themeService = ThemeService(prefs);
    });

    test('Initial themeMode should be ThemeMode.system', () {
      expect(themeService.themeMode, ThemeMode.system);
    });

    test('setTheme should update the themeMode and notify listeners', () async {
      bool listenerWasCalled = false;
      themeService.addListener(() {
        listenerWasCalled = true;
      });

      await themeService.setTheme(ThemeMode.light);

      expect(themeService.themeMode, ThemeMode.light);
      expect(listenerWasCalled, isTrue);
    });

    test('setTheme should persist the selected theme to SharedPreferences', () async {
      await themeService.setTheme(ThemeMode.dark);

      final storedTheme = prefs.getString('theme');
      expect(storedTheme, 'dark');

      await themeService.setTheme(ThemeMode.light);

      final storedTheme2 = prefs.getString('theme');
      expect(storedTheme2, 'light');
    });

    test('loadTheme should correctly load a saved theme from SharedPreferences', () async {
      await prefs.setString('theme', 'light');

      await themeService.loadTheme();

      expect(themeService.themeMode, ThemeMode.light);
    });

    test('loadTheme should default to system theme if the saved value is invalid', () async {
      await prefs.setString('theme', 'funky_theme');

      await themeService.loadTheme();

      expect(themeService.themeMode, ThemeMode.system);
    });

    test('loadTheme should default to system theme if no theme is saved', () async {
      await themeService.loadTheme();

      expect(themeService.themeMode, ThemeMode.system);
    });
  });
}
