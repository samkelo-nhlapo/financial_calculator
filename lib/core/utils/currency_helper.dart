import 'dart:ui' as ui;
import 'package:intl/intl.dart';

class CurrencyHelper {
  static String getCurrencySymbol([String? locale]) {
    try {
      final deviceLocale = locale ?? ui.PlatformDispatcher.instance.locale.toString();
      var format = NumberFormat.simpleCurrency(locale: deviceLocale);
      return format.currencySymbol;
    } catch (e) {
      // Fallback to USD if there's an error
      return NumberFormat.simpleCurrency(locale: 'en_US').currencySymbol;
    }
  }

  static String formatAmount(double amount, [String? locale]) {
    try {
      final deviceLocale = locale ?? ui.PlatformDispatcher.instance.locale.toString();
      var format = NumberFormat.simpleCurrency(locale: deviceLocale);
      return format.format(amount);
    } catch (e) {
      // Fallback to USD if there's an error
      var format = NumberFormat.simpleCurrency(locale: 'en_US');
      return format.format(amount);
    }
  }

  // Get the device locale directly
  static String get deviceLocale {
    return ui.PlatformDispatcher.instance.locale.toString();
  }
}