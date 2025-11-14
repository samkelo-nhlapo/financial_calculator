// This file sets up our app's logging system. Think of it as a control center
// for how our app reports what it's doing, which is super helpful for finding
// and fixing problems (debugging).
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

// We're creating a global logger instance that we can use anywhere in our app.
// This helps us know that the log messages are coming from our financial app.
final log = Logger('FinancialApp');

// This defines a blueprint for a function that can show an error dialog.
// We can pass a function like this into our logging setup to show critical
// errors directly to the user.
typedef ShowErrorDialog = void Function(String title, String content);

// This is the main setup function for our logging system.
// We should call this once when the app starts up.
void setupLogging({ShowErrorDialog? showErrorDialog}) {
  // First, we clear any previous logging configurations to start fresh.
  Logger.root.clearListeners();

  // We set the logging level. `Level.ALL` means it will capture every single
  // log message. We could change this to `Level.INFO` or `Level.WARNING`
  // if we wanted to see fewer logs.
  Logger.root.level = Level.ALL;

  // This is where the magic happens. We listen for any new log records that are created.
  Logger.root.onRecord.listen((record) {
    // We use `debugPrint` because it's smart and avoids dropping log messages
    // on Android if they get too long.
    debugPrint('${record.level.name}: ${record.time}: ${record.message}');

    // If the log record includes an error object, we print that too.
    if (record.error != null) {
      debugPrint('Error: ${record.error}');
    }
    // A stack trace tells us exactly where in the code the error happened, so we print it.
    if (record.stackTrace != null) {
      debugPrint('StackTrace: ${record.stackTrace}');
    }

    // If a really bad error happens (`Level.SEVERE`) and we were given a function
    // to show a dialog, we'll use it now.
    if (record.level == Level.SEVERE && showErrorDialog != null) {
      // We format the error details into a user-friendly message.
      final errorContent = """
Message: ${record.message}
Error: ${record.error}
---
Stack Trace:
${record.stackTrace}
""";
      // And finally, we call the function to show the dialog on the screen.
      showErrorDialog(record.message, errorContent);
    }
  });
}
