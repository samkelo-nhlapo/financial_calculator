import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../l10n/app_localizations.dart';

/// A card that displays a final calculated amount, such as disposable income.
/// It is now tappable to show a summary.
class ResultCard extends StatelessWidget {
  final double amount;
  final bool isPositive;
  final String? locale;
  final VoidCallback? onTap; // Added property to handle tap events

  const ResultCard({
    super.key,
    required this.amount,
    required this.isPositive,
    this.locale,
    this.onTap, // Added to the constructor
  });

  /// Formats the currency using a specific locale or a default.
  String _formatCurrency(double amount, String? locale) {
    // Default to 'en_US' if the locale is null or empty for robust formatting.
    final formatLocale = (locale != null && locale.isNotEmpty) ? locale : 'en_US';
    return NumberFormat.simpleCurrency(locale: formatLocale).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Wrap the Card with GestureDetector to make it tappable
    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isPositive
                  ? [Colors.green.shade400, Colors.green.shade600]
                  : [Colors.red.shade400, Colors.red.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            title: Text(
              l10n.disposableIncome,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            subtitle: Text(
              _formatCurrency(amount, locale),
              style: const TextStyle(
                fontSize: 38,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
