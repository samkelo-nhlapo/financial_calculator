// lib/core/utils/logger.dart
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

// Create a global logger instance for easy access
final log = Logger('FinancialApp');

// Centralized setup function
void setupLogging() {
  Logger.root.level = Level.ALL; // Capture all logs
  Logger.root.onRecord.listen((record) {
    // For this project, we just print to the console.
    // In a real-world app, you might send this to a remote logging service
    // like Sentry, Datadog, or Firebase Crashlytics.
    debugPrint('${record.level.name}: ${record.time}: ${record.message}');
    if (record.error != null) {
      debugPrint('Error: ${record.error}');
    }
    if (record.stackTrace != null) {
      debugPrint('StackTrace: ${record.stackTrace}');
    }
  });
}
