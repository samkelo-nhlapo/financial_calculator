import 'dart:async';

import 'package:financial_calculator/app.dart';
// Import the services and models you need
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  await runZonedGuarded<Future<void>>(
        () async {
      await SentryFlutter.init(
            (options) {
          options.dsn = 'YOUR_SENTRY_DSN'; // Replace with your DSN
          options.tracesSampleRate = 1.0;
        },
      );

      WidgetsFlutterBinding.ensureInitialized();

      // Initialize SharedPreferences once.
      final prefs = await SharedPreferences.getInstance();

      runApp(
        MultiProvider(
          providers: [
            // 1. Provider for SharedPreferences instance.
            // This is provided so that other services can access it.
            Provider<SharedPreferences>.value(value: prefs),

            // 2. Provider for ThemeService, which depends on SharedPreferences.
            // We use ChangeNotifierProxyProvider because it depends on another provider.
            ChangeNotifierProxyProvider<SharedPreferences, ThemeService>(
              // `create` is called only once to create the initial service instance.
              create: (context) => ThemeService(context.read<SharedPreferences>())..loadTheme(),

              // --- THIS IS THE FIX ---
              // `update` is called when dependencies change. We just return the existing `previous` instance.
              // The `??` handles the very first time update is called where `previous` might be null.
              update: (context, _, previous) => previous ?? ThemeService(context.read<SharedPreferences>()),
            ),

            // 3. Provider for LocalStorageService, which also depends on SharedPreferences.
            // Since this provider doesn't notify listeners, a simple ProxyProvider is sufficient.
            ProxyProvider<SharedPreferences, LocalStorageService>(
                update: (context, prefs, _) => LocalStorageService(prefs)
            ),

            // 4. Provider for FinanceModel, which depends on LocalStorageService.
            ChangeNotifierProxyProvider<LocalStorageService, FinanceModel>(
              create: (context) => FinanceModel(
                storageService: context.read<LocalStorageService>(),
              ),
              // --- THIS IS THE FIX ---
              // Same fix as above: `update` should reuse the `previous` instance.
              update: (context, storageService, previous) =>
              previous ?? FinanceModel(storageService: storageService),
            ),
          ],
          child: const MyApp(),
        ),
      );
    },
        (error, stack) {
      Sentry.captureException(error, stackTrace: stack);
    },
  );
}
