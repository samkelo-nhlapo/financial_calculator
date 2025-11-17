import 'dart:async';
import 'dart:io' show Platform;

import 'package:financial_calculator/app.dart';
import 'package:financial_calculator/core/services/app_review_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/notification_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- FIX 1: Define the future as a top-level final variable. ---
// This ensures it is initialized only ONCE when the app starts.
// It is now accessible globally within this file and to app.dart.
final Future<SharedPreferences> servicesFuture = _initServices();

Future<SharedPreferences> _initServices() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  final prefs = await SharedPreferences.getInstance();
  intl.Intl.defaultLocale = Platform.localeName;
  return prefs;
}

void main() {
  // The runZonedGuarded block is perfect for Sentry error handling.
  runZonedGuarded<Future<void>>(
        () async {
      await SentryFlutter.init(
            (options) {
          options.dsn = 'https://bd9c24c3b80d8883703173b6f8b47255@o4510302363910144.ingest.de.sentry.io/4510302366924880';
          options.tracesSampleRate = 1.0;
        },
        // --- FIX 2: MyApp no longer needs the future passed to it. ---
        appRunner: () => runApp(const MyApp()),
      );
    },
        (error, stack) {
      Sentry.captureException(error, stackTrace: stack);
    },
  );
}

// This function remains the same and is used by app.dart.
Widget buildProviders(SharedPreferences prefs, Widget child) {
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
    child: child,
  );
}
