import 'package:flutter/material.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/core/widgets/glass_container.dart';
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
    final textColor = Theme.of(context).colorScheme.onSurface;
    final gradient = LinearGradient(
      colors: isPositive
          ? const [Color(0x5922C55E), Color(0x2E16A34A)]
          : const [Color(0x59EF4444), Color(0x2EF97316)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        borderRadius: BorderRadius.circular(20),
        blur: 22,
        opacity: 0.12,
        borderOpacity: 0.35,
        child: Container(
          key: const Key('result_card_container'),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.disposableIncome,
                style: TextStyle(
                  fontSize: 16,
                  color: textColor.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                _formatCurrency(amount, locale),
                key: const Key('result_card_amount'),
                style: TextStyle(
                  fontSize: 36,
                  color: textColor,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
