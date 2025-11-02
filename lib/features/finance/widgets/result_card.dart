import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../l10n/app_localizations.dart';

/// A card that displays a final calculated amount, such as disposable income.
/// It is now tappable to show a summary.
class ResultCard extends StatelessWidget {
  final double amount;
  final bool isPositive;
  final String? locale;
  final VoidCallback? onTap;

  const ResultCard({
    super.key,
    required this.amount,
    required this.isPositive,
    this.locale,
    this.onTap,
  });

  /// Formats the currency using a specific locale or a default.
  String _formatCurrency(double amount, String? locale) {
    final formatLocale = (locale != null && locale.isNotEmpty) ? locale : 'en_US';
    return NumberFormat.simpleCurrency(locale: formatLocale).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          key: const Key('result_card_container'), // Add a key to the container for testing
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
              // SOLUTION: Add the key that the test is looking for.
              key: const Key('result_card_amount'),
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
