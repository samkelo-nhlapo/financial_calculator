// lib/core/services/logger_service.dart
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// A simple service to configure and provide a global logger.
class LoggerService {
  // Create a top-level logger for the entire application.
  static final AppLogger = Logger('FinancialCalculatorApp');

  /// Configures the logger for the application.
  ///
  /// In debug mode, it prints all log levels to the console.
  /// In release mode, it only prints severe errors and above to prevent log spam.
  static void setup() {
    // Set the log level based on the build mode.
    Logger.root.level = kDebugMode ? Level.ALL : Level.SEVERE;

    // Set up a listener to handle log records.
    Logger.root.onRecord.listen((record) {
      // The kDebugMode check ensures that logs only appear in the console
      // during development, keeping the release build clean.
      if (kDebugMode) {
        // Use debugPrint for better handling of long logs in Flutter.
        debugPrint(
          '${record.level.name}: ${record.time}: [${record.loggerName}] ${record.message}',
        );
        // Also print the error object and stack trace if they exist.
        if (record.error != null) {
          debugPrint('Error: ${record.error}');
        }
        if (record.stackTrace != null) {
          debugPrint('StackTrace: ${record.stackTrace}');
        }
      }
    });
  }
}
