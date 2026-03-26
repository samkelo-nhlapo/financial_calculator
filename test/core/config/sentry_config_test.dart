import 'package:financial_calculator/core/config/sentry_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SentryConfig', () {
    test('detects whether a DSN is configured', () {
      expect(SentryConfig.hasConfiguredDsn(null), isFalse);
      expect(SentryConfig.hasConfiguredDsn(''), isFalse);
      expect(SentryConfig.hasConfiguredDsn('   '), isFalse);
      expect(SentryConfig.hasConfiguredDsn('https://example.com/123'), isTrue);
    });

    test('disables tracing when no DSN is configured', () {
      expect(
        SentryConfig.resolveTracesSampleRate(
          dsn: '',
          rawSampleRate: '0.7',
        ),
        0.0,
      );
    });

    test('uses the default sample rate when the define is invalid', () {
      expect(
        SentryConfig.resolveTracesSampleRate(
          dsn: 'https://example.com/123',
          rawSampleRate: 'not-a-number',
        ),
        SentryConfig.defaultTracesSampleRate,
      );
    });

    test('clamps tracing sample rates to the valid range', () {
      expect(
        SentryConfig.resolveTracesSampleRate(
          dsn: 'https://example.com/123',
          rawSampleRate: '-1',
        ),
        0.0,
      );
      expect(
        SentryConfig.resolveTracesSampleRate(
          dsn: 'https://example.com/123',
          rawSampleRate: '2',
        ),
        1.0,
      );
      expect(
        SentryConfig.resolveTracesSampleRate(
          dsn: 'https://example.com/123',
          rawSampleRate: '0.35',
        ),
        0.35,
      );
    });
  });
}
