import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Assuming your ThemeService is in this location
import 'package:financial_calculator/core/services/theme_service.dart';

void main() {
  // FIX: Initialize the test binding. This is crucial for setting up
  // mocks for platform-dependent services like SharedPreferences.
  TestWidgetsFlutterBinding.ensureInitialized();

  // Group tests for the ThemeService
  group('ThemeService Unit Tests', () {
    late ThemeService themeService;
    late SharedPreferences prefs;

    // This setup method runs before each test
    setUp(() async {
      // Use fake initial values for SharedPreferences to create a mock instance.
      // This allows us to test without using actual device storage.
      SharedPreferences.setMockInitialValues({}); // No initial values needed for most tests

      // Create a real SharedPreferences instance that uses our mock values
      prefs = await SharedPreferences.getInstance();

      // Create a new ThemeService instance for each test to ensure isolation
      themeService = ThemeService(prefs);
    });

    // ... (The rest of your test code is perfect and does not need any changes) ...

    test('Initial themeMode should be ThemeMode.system', () {
      // The service should default to the system theme before anything is set.
      expect(themeService.themeMode, ThemeMode.system);
    });

    test('setTheme should update the themeMode and notify listeners', () async { // Mark as async
      // Arrange: Add a listener to check if it gets called
      bool listenerWasCalled = false;
      themeService.addListener(() {
        listenerWasCalled = true;
      });

      // Act: Change the theme to light mode
      await themeService.setTheme(ThemeMode.light); // await the setTheme call

      // Assert: Check that the themeMode is updated and the listener was notified
      expect(themeService.themeMode, ThemeMode.light);
      expect(listenerWasCalled, isTrue);
    });

    test('setTheme should persist the selected theme to SharedPreferences', () async {
      // Act: Set the theme to dark mode
      await themeService.setTheme(ThemeMode.dark);

      // Assert: Verify that the correct string 'dark' was saved to storage
      final storedTheme = prefs.getString('theme');
      expect(storedTheme, 'dark');

      // Act: Set the theme to light mode
      await themeService.setTheme(ThemeMode.light);

      // Assert: Verify that the storage was updated to 'light'
      final storedTheme2 = prefs.getString('theme');
      expect(storedTheme2, 'light');
    });

    test('loadTheme should correctly load a saved theme from SharedPreferences', () async {
      // Arrange: Manually set a theme preference in our mock storage
      await prefs.setString('theme', 'light');

      // Act: Call loadTheme to make the service read from storage
      await themeService.loadTheme();

      // Assert: Check that the themeMode is now light
      expect(themeService.themeMode, ThemeMode.light);
    });

    test('loadTheme should default to system theme if the saved value is invalid', () async {
      // Arrange: Set an invalid theme value in storage
      await prefs.setString('theme', 'funky_theme');

      // Act: Load the theme
      await themeService.loadTheme();

      // Assert: The service should gracefully fall back to the system theme
      expect(themeService.themeMode, ThemeMode.system);
    });

    test('loadTheme should default to system theme if no theme is saved', () async {
      // Arrange: Ensure no theme is set in storage (which is the default state)

      // Act: Load the theme
      await themeService.loadTheme();

      // Assert: The service should remain on the system theme
      expect(themeService.themeMode, ThemeMode.system);
    });
  });
}
