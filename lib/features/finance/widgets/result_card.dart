// lib/features/finance/widgets/result_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../l10n/app_localizations.dart';class ResultCard extends StatelessWidget {
  final double amount;
  final bool isPositive;
  final String? locale;

  const ResultCard({
    super.key,
    required this.amount,
    required this.isPositive,
    this.locale,
  });

  String _formatCurrency(double amount, String? locale) {
    final formatLocale = locale ?? 'en_ZA';
    return NumberFormat.simpleCurrency(locale: formatLocale).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    // ... (Paste the _buildResultCard logic here, converting it to a stateless widget) ...
    // Replace calls to _formatCurrency with the local one, and l10n with AppLocalizations.of(context)!
    final l10n = AppLocalizations.of(context)!;
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isPositive
                ? [Colors.green.shade300, Colors.green.shade500]
                : [Colors.red.shade300, Colors.red.shade500],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          title: Text(
            l10n.disposableIncome,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Text(
            _formatCurrency(amount, locale),
            style: const TextStyle(
              fontSize: 36,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
