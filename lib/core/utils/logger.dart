// lib/core/utils/logger.dart
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// A global logger instance for easy access throughout the app.
final log = Logger('FinancialApp');

/// Configures the logging for the application.
///
/// This setup captures all log levels and prints them to the debug console.
/// In a production environment, this could be configured to send logs to a remote service.
void setupLogging() {
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    debugPrint('${record.level.name}: ${record.time}: ${record.message}');
    if (record.error != null) {
      debugPrint('Error: ${record.error}');
    }
    if (record.stackTrace != null) {
      debugPrint('StackTrace: ${record.stackTrace}');
    }
  });
}
