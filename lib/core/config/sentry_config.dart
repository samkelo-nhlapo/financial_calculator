import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

class SentryConfig {
  static const String dsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue: '',
  );
  static const String tracesSampleRateRaw = String.fromEnvironment(
    'SENTRY_TRACES_SAMPLE_RATE',
    defaultValue: '0.2',
  );
  static const double defaultTracesSampleRate = 0.2;

  static bool get isEnabled => hasConfiguredDsn(dsn);

  static bool hasConfiguredDsn(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  static double get tracesSampleRate => resolveTracesSampleRate(
        dsn: dsn,
        rawSampleRate: tracesSampleRateRaw,
      );

  static double resolveTracesSampleRate({
    required String? dsn,
    required String rawSampleRate,
  }) {
    if (!hasConfiguredDsn(dsn)) {
      return 0.0;
    }

    final parsed = double.tryParse(rawSampleRate);
    if (parsed == null || parsed.isNaN) {
      return defaultTracesSampleRate;
    }
    if (parsed < 0.0) {
      return 0.0;
    }
    if (parsed > 1.0) {
      return 1.0;
    }
    return parsed;
  }

  static bool get autoInitializeNativeSdk => !kIsWeb && !Platform.isLinux;
}
