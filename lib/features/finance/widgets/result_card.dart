import 'package:flutter/material.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import '../../../l10n/app_localizations.dart';

class ResultCard extends StatelessWidget {
  final double amount;
  final bool isPositive;
  final String? locale;
  final String? currencyCode;
  final VoidCallback? onTap;

  const ResultCard({
    super.key,
    required this.amount,
    required this.isPositive,
    this.locale,
    this.currencyCode,
    this.onTap,
  });

  String _formatCurrency(double amount, String? locale) {
    return CurrencyHelper.formatAmount(amount, locale, currencyCode);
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
          key: const Key('result_card_container'),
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
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
