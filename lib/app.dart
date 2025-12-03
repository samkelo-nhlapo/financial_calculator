// lib/app.dart

import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/auth/screens/auth_screen.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// --- FIX 1: Rename the class to match what main.dart is calling ---
class FinancialCalculatorApp extends StatelessWidget {
  const FinancialCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    // --- FIX 2: Remove the FutureBuilder and buildProviders ---
    // The providers are already set up by main.dart.
    // We just need to 'watch' for the ThemeService to get theme changes.
    final themeService = context.watch<ThemeService>();

    return MaterialApp(
      title: 'Financial Calculator',
      debugShowCheckedModeBanner: false,
      // Theming
      themeMode: themeService.themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.light),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark),
      ),
      // Localization
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // The entry point of the app UI is now the AuthScreen
      home: const AuthScreen(),
    );
  }
}
