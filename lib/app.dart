// lib/app.dart

import 'package:financial_calculator/core/config/app_metadata.dart';
import 'package:financial_calculator/core/themes/app_themes.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/auth/screens/auth_screen.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FinancialCalculatorApp extends StatelessWidget {
  const FinancialCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = context.watch<ThemeService>();

    return MaterialApp(
      title: AppMetadata.appName,
      debugShowCheckedModeBanner: false,
      themeMode: themeService.themeMode,
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AuthScreen(),
    );
  }
}
