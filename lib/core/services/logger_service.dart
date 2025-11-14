// This is our very own logging helper for the app.
// It's built on top of the 'logging' package and makes it easy to see
// what's happening inside the app, especially when we're trying to fix things.
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

class LoggerService {
  // We create a special logger just for our app.
  // This helps us distinguish our app's messages from other logs.
  static final AppLogger = Logger('FinancialCalculatorApp');

  // This `setup` method configures our logging system.
  // We should call this once when the app starts.
  static void setup() {
    // We decide what kind of messages to show.
    // If we're in debug mode (developing), we show everything (Level.ALL).
    // If the app is released to users, we only show critical errors (Level.SEVERE).
    Logger.root.level = kDebugMode ? Level.ALL : Level.SEVERE;

    // Here, we tell the logger what to do when it gets a new message.
    Logger.root.onRecord.listen((record) {
      // We only want to print logs when we're in debug mode.
      if (kDebugMode) {
        // We use `debugPrint` to print a nicely formatted log message.
        // It includes the severity level, timestamp, logger name, and the message itself.
        debugPrint(
          '${record.level.name}: ${record.time}: [${record.loggerName}] ${record.message}',
        );
        // If there was an error object included with the log, we print it too.
        if (record.error != null) {
          debugPrint('Error: ${record.error}');
        }
        // And if there's a stack trace, we print that as well. This is super
        // helpful for figuring out where an error happened.
        if (record.stackTrace != null) {
          debugPrint('StackTrace: ${record.stackTrace}');
        }
      }
    });
  }
}
