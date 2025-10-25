// lib/core/utils/logger.dart
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

// Create a global logger instance for easy access
final log = Logger('FinancialApp');

// A type definition for our error dialog function.
// This defines the shape of the function that the logger will call.
typedef ShowErrorDialog = void Function(String title, String content);

// Centralized setup function, now accepting an optional callback.
void setupLogging({ShowErrorDialog? showErrorDialog}) {
  // Make sure we only have one listener. This prevents duplicates during hot reloads.
  Logger.root.clearListeners();

  Logger.root.level = Level.ALL; // Capture all log levels.
  Logger.root.onRecord.listen((record) {
    // Always print to the debug console for developers.
    debugPrint('${record.level.name}: ${record.time}: ${record.message}');
    if (record.error != null) {
      debugPrint('Error: ${record.error}');
    }
    if (record.stackTrace != null) {
      debugPrint('StackTrace: ${record.stackTrace}');
    }

    // If it's a severe error and a dialog-showing function has been provided, use it.
    if (record.level == Level.SEVERE && showErrorDialog != null) {
      final errorContent = """
Message: ${record.message}
Error: ${record.error}
---
Stack Trace:
${record.stackTrace}
""";
      // Call the function that was passed in from the UI layer.
      showErrorDialog(record.message, errorContent);
    }
  });
}
