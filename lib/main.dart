import 'dart:async';
import 'dart:io' show Platform;

import 'package:financial_calculator/app.dart';
import 'package:financial_calculator/core/services/app_review_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
// --- 1. Import the Notification Service ---
import 'package:financial_calculator/core/services/notification_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  await runZonedGuarded<Future<void>>(
        () async {
      // Use SentryWidgetsFlutterBinding which calls ensureInitialized() internally.
      SentryWidgetsFlutterBinding.ensureInitialized();

      // --- 2. Initialize the Notification Service ---
      // This needs to be done early, before the app runs.
      await NotificationService().init();

      final prefs = await SharedPreferences.getInstance();

      // Set the default locale for the intl package for formatting.
      intl.Intl.defaultLocale = Platform.localeName;

      await SentryFlutter.init(
            (options) {
          options.dsn =
          'https://bd9c24c3b80d8883703173b6f8b47255@o4510302363910144.ingest.de.sentry.io/4510302366924880';
          options.tracesSampleRate = 1.0;
        },
        appRunner: () => runApp(
          _buildApp(prefs),
        ),
      );
    },
        (error, stack) {
      Sentry.captureException(error, stackTrace: stack);
    },
  );
}

// The _buildApp method remains unchanged.
Widget _buildApp(SharedPreferences prefs) {
  return MultiProvider(
    providers: [
      Provider<SharedPreferences>.value(value: prefs),
      ChangeNotifierProvider(
        create: (context) =>
        ThemeService(context.read<SharedPreferences>())..loadTheme(),
      ),
      ProxyProvider<SharedPreferences, LocalStorageService>(
          update: (context, prefs, _) => LocalStorageService(prefs)),
      ProxyProvider<SharedPreferences, AppReviewService>(
        update: (context, prefs, _) => AppReviewService(prefs),
      ),
      ChangeNotifierProxyProvider2<LocalStorageService, AppReviewService,
          FinanceModel>(
        create: (context) => FinanceModel(
          storageService: context.read<LocalStorageService>(),
          reviewService: context.read<AppReviewService>(),
        )..loadAllData(),
        update: (context, localStorage, reviewService, previous) =>
        previous ??
            FinanceModel(
                storageService: localStorage, reviewService: reviewService),
      ),
    ],
    child: const MyApp(),
  );
}
