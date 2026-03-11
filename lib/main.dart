import 'dart:async';
import 'dart:io' show Platform;
import 'package:financial_calculator/app.dart';
import 'package:financial_calculator/core/services/app_review_service.dart';
import 'package:financial_calculator/core/services/auth_service.dart';
import 'package:financial_calculator/core/services/backup_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/notification_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sentryDsn =
    'https://bd9c24c3b80d8883703173b6f8b47255@o4510302363910144.ingest.de.sentry.io/4510302366924880';
const _sentryTracesSampleRate = String.fromEnvironment(
  'SENTRY_TRACES_SAMPLE_RATE',
  defaultValue: '0.2',
);

Future<SharedPreferences> _initServices() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  final prefs = await SharedPreferences.getInstance();
  intl.Intl.defaultLocale = CurrencyHelper.resolveLocale(Platform.localeName);
  return prefs;
}

void main() {
  runZonedGuarded<Future<void>>(
    () async {
      await SentryFlutter.init(
        (options) {
          options.dsn = _sentryDsn.isEmpty ? null : _sentryDsn;
          options.tracesSampleRate = _sentryDsn.isEmpty
              ? 0.0
              : double.tryParse(_sentryTracesSampleRate) ?? 0.2;
          options.autoInitializeNativeSdk = !Platform.isLinux;
        },
        appRunner: () async {
          final prefs = await _initServices();
          runApp(buildProviders(prefs, const FinancialCalculatorApp()));
        },
      );
    },
    (error, stack) {
      Sentry.captureException(error, stackTrace: stack);
    },
  );
}

Widget buildProviders(SharedPreferences prefs, Widget child) {
  return MultiProvider(
    providers: [
      Provider<SharedPreferences>.value(value: prefs),
      Provider<AuthService>(create: (_) => AuthService()),
      ChangeNotifierProvider(
        create: (context) =>
            ThemeService(context.read<SharedPreferences>())..loadTheme(),
      ),
      ChangeNotifierProvider(
        create: (context) =>
            LocalStorageService(context.read<SharedPreferences>()),
      ),
      Provider<AppReviewService>(
        create: (context) =>
            AppReviewService(context.read<SharedPreferences>()),
      ),
      ChangeNotifierProvider(
        create: (context) => FinanceModel(
          storageService: context.read<LocalStorageService>(),
          reviewService: context.read<AppReviewService>(),
        )..loadAllData(),
      ),
      Provider(
        create: (context) => BackupService(
          financeModel: context.read<FinanceModel>(),
          localStorageService: context.read<LocalStorageService>(),
          themeService: context.read<ThemeService>(),
          notificationService: NotificationService(),
        ),
      ),
    ],
    child: child,
  );
}
