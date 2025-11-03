import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/screens/expense_screen.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The root widget of the application.
///
/// This widget is the starting point of the UI. It sets up the [MaterialApp]
/// which configures the overall app theme, localization, and the initial screen.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Subscribes to theme changes using the Provider package.
    // Whenever the theme is changed in ThemeService, this widget will rebuild.
    final themeService = context.watch<ThemeService>();

    return MaterialApp(
      title: 'Financial Calculator',
      debugShowCheckedModeBanner: false,

      // --- Theme Configuration ---
      // The themeMode is controlled by the ThemeService.
      themeMode: themeService.themeMode,
      // Defines the light theme for the application.
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      ),
      // Defines the dark theme for the application.
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),

      // --- Localization Configuration ---
      // Sets up the delegates and supported locales for internationalization.
      // This allows the app to be translated into different languages.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,

      // --- Home Screen ---
      // The first screen that users see when they open the app.
      home: const ExpenseScreen(),
    );
  }
}
