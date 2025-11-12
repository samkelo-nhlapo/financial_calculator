import 'dart:async';

import 'package:financial_calculator/app.dart';
// Import the services and models you need
import 'package:financial_calculator/core/services/app_review_service.dart'; // <-- 1. IMPORT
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
      // It's better to initialize WidgetsFlutterBinding before Sentry
      //WidgetsFlutterBinding.ensureInitialized();
          SentryWidgetsFlutterBinding.ensureInitialized();


      await SentryFlutter.init(
            (options) {
          options.dsn = 'https://bd9c24c3b80d8883703173b6f8b47255@o4510302363910144.ingest.de.sentry.io/4510302366924880'; // Replace with your DSN
          options.tracesSampleRate = 1.0;
        },
      );

      // Initialize SharedPreferences once.
      final prefs = await SharedPreferences.getInstance();

      runApp(
        MultiProvider(
          providers: [
            // Provider for SharedPreferences instance.
            Provider<SharedPreferences>.value(value: prefs),

            // Provider for ThemeService
            ChangeNotifierProvider(
              create: (context) => ThemeService(context.read<SharedPreferences>())..loadTheme(),
            ),

            // Provider for LocalStorageService
            ProxyProvider<SharedPreferences, LocalStorageService>(
                update: (context, prefs, _) => LocalStorageService(prefs)
            ),

            // --- 2. CREATE AND PROVIDE THE NEW SERVICE ---
            // It depends on SharedPreferences, so we use a ProxyProvider.
            ProxyProvider<SharedPreferences, AppReviewService>(
              update: (context, prefs, _) => AppReviewService(prefs),
            ),

            // --- 3. UPDATE THE FINANCE MODEL PROVIDER ---
            // It now depends on TWO services. We'll use ProxyProvider2.
            ChangeNotifierProxyProvider2<LocalStorageService, AppReviewService, FinanceModel>(
              // `create` is called to build the model, reading the two services from context.
              create: (context) => FinanceModel(
                storageService: context.read<LocalStorageService>(),
                reviewService: context.read<AppReviewService>(),
              )..loadAllData(), // It's good practice to load initial data here.

              // `update` is called when dependencies change.
              // Here, we just return the existing instance.
              update: (context, localStorage, reviewService, previous) =>
              previous ?? FinanceModel(storageService: localStorage, reviewService: reviewService),
            ),
          ],
          child: const MyApp(), // Assuming your app's root widget is MyApp or similar
        ),
      );
    },
        (error, stack) {
      Sentry.captureException(error, stackTrace: stack);
    },
  );
}
