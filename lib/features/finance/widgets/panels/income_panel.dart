import 'package:flutter/material.dart';
import '../../models/transaction_item.dart';
import 'package:financial_calculator/l10n/app_localizations.dart'; // Fixed import path
import 'package:financial_calculator/core/utils/currency_helper.dart'; // Add this import

class IncomePanel extends StatelessWidget {
  final List<TransactionItem> incomes;
  final Function(TransactionItem) onDelete;
  final Function(TransactionItem) onEdit;
  final VoidCallback onAdd;
  final String? locale;
  final String? currencyCode;

  const IncomePanel({
    super.key,
    required this.incomes,
    required this.onDelete,
    required this.onEdit,
    required this.onAdd,
    this.locale,
    this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final currentLocale = locale ?? CurrencyHelper.deviceLocale;
    final currencyFormat = CurrencyHelper.currencyFormat(
      currentLocale,
      currencyCode,
    );

    final double totalIncomes =
        incomes.fold(0.0, (sum, item) => sum + item.amount);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.trending_up, color: Colors.green[700]),
        title: Text(
          localizations?.income ?? 'Income',
          style: theme.textTheme.titleLarge,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (totalIncomes > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  currencyFormat.format(totalIncomes),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.green[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            IconButton(
              icon: Icon(Icons.add_circle, color: theme.colorScheme.primary),
              onPressed: onAdd,
              tooltip: localizations?.addIncome ?? 'Add Income',
            ),
            const SizedBox(width: 0),
          ],
        ),
        children: <Widget>[
          if (incomes.isEmpty)
            ListTile(
              title: Text(
                'No income items yet.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurface
                      .withAlpha((255 * 0.6).round()),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: incomes.length,
              itemBuilder: (context, index) {
                final income = incomes[index];

                // --- NEW: Conditionally add a subtitle for frequency ---
                Widget? subtitle;
                if (income.frequency != IncomeFrequency.none) {
                  // Capitalize the first letter for display
                  final frequencyText = income.frequency.name[0].toUpperCase() +
                      income.frequency.name.substring(1);
                  subtitle = Text(
                    frequencyText,
                    style: TextStyle(
                      color: theme.colorScheme.secondary,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  );
                }
                // --- END OF NEW LOGIC ---

                return ListTile(
                  leading: Icon(income.icon, color: Colors.green[700]),
                  title: Text(
                    income.name,
                    style: theme.textTheme.bodyMedium,
                  ),
                  // --- FIX: Add the subtitle here ---
                  subtitle: subtitle,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.green[100]!),
                        ),
                        child: Text(
                          currencyFormat.format(income.amount),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[800],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon:
                            Icon(Icons.delete, color: theme.colorScheme.error),
                        onPressed: () => onDelete(income),
                        tooltip: localizations?.itemDeleted ?? 'Delete Item',
                      ),
                    ],
                  ),
                  onTap: () => onEdit(income),
                );
              },
              separatorBuilder: (context, index) {
                return const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                );
              },
            ),
        ],
      ),
    );
  }
}
