// lib/main.dart
import 'package:flutter/material.dart';
// FIX: Add this import for Flutter's localization services
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/services/theme_service.dart';
import 'core/themes/app_themes.dart';
import 'core/utils/logger.dart';
import 'features/finance/screens/expense_screen.dart';
import 'l10n/app_localizations.dart';

/// The entry point of the application.
///
/// Initializes logging, shared preferences, and the theme service before running the app.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupLogging();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeService(prefs)..loadTheme(),
      child: const MyApp(),
    ),
  );
}

/// The root widget of the application.
///
/// Sets up the [MaterialApp] with localization, theming, and the home screen.
class MyApp extends StatelessWidget {
  /// Creates the main application widget.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);

    return MaterialApp(
      title: 'Financial Calculator',
      // The 'const' keyword is now valid because all delegates are recognized as constants.
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
      ],
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: themeService.themeMode,
      home: const ExpenseScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
