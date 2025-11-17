import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/auth/screens/auth_screen.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:financial_calculator/main.dart'; // Import main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyApp extends StatelessWidget {
  // --- FIX 3: Constructor is now a simple const. No parameter needed. ---
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      // --- FIX 4: Use the global `servicesFuture` from main.dart ---
      future: servicesFuture,
      builder: (context, snapshot) {
        // The rest of your logic remains the same.
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(
            home: SplashScreen(),
            debugShowCheckedModeBanner: false,
          );
        }

        if (snapshot.hasError) {
          // You can log the error to Sentry here if you want
          Sentry.captureException(snapshot.error, stackTrace: snapshot.stackTrace);
          return const MaterialApp(
            home: ErrorScreen(),
            debugShowCheckedModeBanner: false,
          );
        }

        final prefs = snapshot.data!;

        return buildProviders(
          prefs,
          Consumer<ThemeService>(
            builder: (context, themeService, child) {
              return MaterialApp(
                title: 'Financial Calculator',
                debugShowCheckedModeBanner: false,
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
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const AuthScreen(),
              );
            },
          ),
        );
      },
    );
  }
}

// Helper widgets remain unchanged
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('App failed to initialize.')));
  }
}
