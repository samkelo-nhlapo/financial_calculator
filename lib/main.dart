import 'dart:async'; // Required for runZonedGuarded

import 'package:financial_calculator/app.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart'; // 1. Import Sentry
import 'package:shared_preferences/shared_preferences.dart';

/// The main entry point for the application.
///
/// This function sets up the following:
/// 1.  **Error Handling**: It uses [runZonedGuarded] to catch all uncaught asynchronous
///     errors and reports them to Sentry.
/// 2.  **Sentry Initialization**: It initializes the Sentry SDK for performance
///     monitoring and crash reporting. The DSN should be replaced with a valid one
///     from your Sentry project.
/// 3.  **Service Initialization**: It initializes [SharedPreferences] for local data
///     storage and the [ThemeService] to manage the app's theme, loading the
///     user's preferred theme before the app starts.
/// 4.  **State Management**: It uses [MultiProvider] to make services like
///     [ThemeService] available to the entire widget tree.
/// 5.  **App Execution**: It runs the main application widget, [MyApp].
Future<void> main() async {
  // Use runZonedGuarded to catch all errors and report them to Sentry.
  await runZonedGuarded<Future<void>>(
        () async {
      // This is the main execution block of your app.

      // 2. Initialize Sentry.
      // This MUST be done inside the guarded zone but before runApp().
      await SentryFlutter.init(
            (options) {
          // IMPORTANT: Replace this with the DSN from your Sentry project.
          options.dsn = 'https://bd9c24c3b80d8883703173b6f8b47255@o4510302363910144.ingest.de.sentry.io/4510302366924880';

          // Set tracesSampleRate to 1.0 to capture 100% of transactions for performance monitoring.
          // For production, a lower value like 0.2 is recommended.
          options.tracesSampleRate = 1.0;
        },
      );

      // 3. Ensure Flutter bindings are initialized before calling native code.
      WidgetsFlutterBinding.ensureInitialized();

      // 4. Initialize SharedPreferences and your ThemeService.
      final prefs = await SharedPreferences.getInstance();
      final themeService = ThemeService(prefs);
      await themeService.loadTheme(); // Load theme settings before the app starts.

      // 5. Run the app within a MultiProvider for state management.
      runApp(
        MultiProvider(
          providers: [
            // Use .value since themeService is created before the provider.
            ChangeNotifierProvider.value(
              value: themeService,
            ),
            // You can add other providers here in the future.
          ],
          child: const MyApp(),
        ),
      );
    },
    // This is the crash handler. It's called for any unhandled error.
    // It sends the error and stack trace directly to Sentry.
        (error, stack) {
      Sentry.captureException(error, stackTrace: stack);
    },
  );
}
