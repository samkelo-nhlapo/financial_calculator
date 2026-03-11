import 'dart:ui' as ui;
import 'package:intl/intl.dart';

class CurrencyHelper {
  static const _fallbackLocale = 'en_US';
  static const supportedCurrencyCodes = <String>[
    'USD',
    'EUR',
    'GBP',
    'ZAR',
    'KES',
    'NGN',
    'JPY',
  ];

  static const _currencyDisplayNames = <String, String>{
    'USD': 'US Dollar',
    'EUR': 'Euro',
    'GBP': 'British Pound',
    'ZAR': 'South African Rand',
    'KES': 'Kenyan Shilling',
    'NGN': 'Nigerian Naira',
    'JPY': 'Japanese Yen',
  };

  static NumberFormat currencyFormat([String? locale, String? currencyCode]) {
    return NumberFormat.simpleCurrency(
      locale: resolveLocale(locale),
      name: _normalizeCurrencyCode(currencyCode),
    );
  }

  static String resolveLocale([String? locale]) {
    final normalized = _normalizeLocale(
      locale ?? ui.PlatformDispatcher.instance.locale.toString(),
    );

    if (normalized == null) {
      return _fallbackLocale;
    }

    if (_isSupportedLocale(normalized)) {
      return normalized;
    }

    final separatorIndex = normalized.indexOf('_');
    if (separatorIndex > 0) {
      final languageOnly = normalized.substring(0, separatorIndex);
      if (_isSupportedLocale(languageOnly)) {
        return languageOnly;
      }
    }

    return _fallbackLocale;
  }

  static String getCurrencySymbol([String? locale, String? currencyCode]) {
    return currencyFormat(locale, currencyCode).currencySymbol;
  }

  static String formatAmount(
    double amount, [
    String? locale,
    String? currencyCode,
  ]) {
    return currencyFormat(locale, currencyCode).format(amount);
  }

  static String get deviceLocale {
    return resolveLocale();
  }

  static String effectiveCurrencyCode([
    String? preferredCurrencyCode,
    String? locale,
  ]) {
    final normalizedCode = _normalizeCurrencyCode(preferredCurrencyCode);
    if (normalizedCode != null) {
      return normalizedCode;
    }

    final format = currencyFormat(locale);
    return format.currencyName ?? format.currencySymbol;
  }

  static String currencyDisplayName(String currencyCode) {
    final normalizedCode = _normalizeCurrencyCode(currencyCode);
    if (normalizedCode == null) {
      return currencyCode;
    }
    return _currencyDisplayNames[normalizedCode] ?? normalizedCode;
  }

  static bool _isSupportedLocale(String locale) {
    try {
      NumberFormat.simpleCurrency(locale: locale);
      return true;
    } catch (_) {
      return false;
    }
  }

  static String? _normalizeLocale(String locale) {
    final trimmed = locale.trim();
    if (trimmed.isEmpty || trimmed == 'C' || trimmed == 'POSIX') {
      return null;
    }

    final withoutEncoding = trimmed.split('.').first;
    return withoutEncoding.replaceAll('-', '_');
  }

  static String? _normalizeCurrencyCode(String? currencyCode) {
    if (currencyCode == null) {
      return null;
    }

    final normalizedCode = currencyCode.trim().toUpperCase();
    if (normalizedCode.isEmpty) {
      return null;
    }

    return normalizedCode;
  }
}
