import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class AmountInput {
  static NumberFormat editingFormat(String locale) {
    final format = NumberFormat.decimalPattern(locale);
    format.turnOffGrouping();
    return format;
  }

  static String formatEditing(double? value, String locale) {
    if (value == null) return '';
    return editingFormat(locale).format(value);
  }

  static double? parse(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    final sanitized = trimmed.replaceAll(',', '.');
    return double.tryParse(sanitized);
  }

  static List<TextInputFormatter> formatters() {
    return [FilteringTextInputFormatter.allow(RegExp(r'^\d*[,.]?\d*'))];
  }
}
