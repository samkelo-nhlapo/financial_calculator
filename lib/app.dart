import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/screens/expense_screen.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The root widget of the application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch for theme changes from the ThemeService.
    final themeService = context.watch<ThemeService>();

    return MaterialApp(
      title: 'Financial Calculator',
      debugShowCheckedModeBanner: false,

      // --- Theme Configuration ---
      themeMode: themeService.themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),

      // --- Localization Configuration (CORRECTED) ---
      // The `AppLocalizations` class itself is a delegate.
      // We also need the delegates for built-in Flutter widgets.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,

      // --- Home Screen ---
      home: const ExpenseScreen(),
    );
  }
}
