import 'dart:async';
import 'dart:io' show Platform; // 1. Import Platform

import 'package:financial_calculator/app.dart';
import 'package:financial_calculator/core/services/app_review_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
//import 'package.financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl; // 2. Import intl package
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  await runZonedGuarded<Future<void>>(
        () async {
      // Use SentryWidgetsFlutterBinding instead of WidgetsFlutterBinding.ensureInitialized();
      // It calls ensureInitialized() internally.
      SentryWidgetsFlutterBinding.ensureInitialized();

      final prefs = await SharedPreferences.getInstance();


      // 3. Set the default locale for the intl package
      // This uses the device's locale to format numbers, dates, and currencies correctly.
      intl.Intl.defaultLocale = Platform.localeName;

      await SentryFlutter.init(
            (options) {
          options.dsn = 'https://bd9c24c3b80d8883703173b6f8b47255@o4510302363910144.ingest.de.sentry.io/4510302366924880';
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

// It's cleaner to move the app's widget tree into a separate method
Widget _buildApp(SharedPreferences prefs) {
  return MultiProvider(
    providers: [
      Provider<SharedPreferences>.value(value: prefs),
      ChangeNotifierProvider(
        create: (context) => ThemeService(context.read<SharedPreferences>())..loadTheme(),
      ),
      ProxyProvider<SharedPreferences, LocalStorageService>(
          update: (context, prefs, _) => LocalStorageService(prefs)
      ),
      ProxyProvider<SharedPreferences, AppReviewService>(
        update: (context, prefs, _) => AppReviewService(prefs),
      ),
      ChangeNotifierProxyProvider2<LocalStorageService, AppReviewService, FinanceModel>(
        create: (context) => FinanceModel(
          storageService: context.read<LocalStorageService>(),
          reviewService: context.read<AppReviewService>(),
        )..loadAllData(),
        update: (context, localStorage, reviewService, previous) =>
        previous ?? FinanceModel(storageService: localStorage, reviewService: reviewService),
      ),
    ],
    child: const MyApp(),
  );
}
