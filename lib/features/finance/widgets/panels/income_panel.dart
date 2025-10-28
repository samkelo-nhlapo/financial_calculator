import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/transaction_item.dart';
import '../../../../l10n/app_localizations.dart';

class IncomePanel extends StatelessWidget {
  final List<TransactionItem> incomes;
  final Function(TransactionItem) onDelete;
  final Function(TransactionItem) onEdit;
  final VoidCallback onAdd;
  final String? locale;

  const IncomePanel({
    super.key,
    required this.incomes,
    required this.onDelete,
    required this.onEdit,
    required this.onAdd,
    this.locale,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.simpleCurrency(locale: locale);

    final double totalIncomes = incomes.fold(0.0, (sum, item) => sum + item.amount);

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
        children: incomes.isEmpty
            ? [const ListTile(title: Text('No income items yet.'))]
            : incomes.map((income) {
          return ListTile(
            title: Text(income.name),
            // FIX: The trailing property now contains a Row with three distinct widgets.
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. The amount Text
                Text(currencyFormat.format(income.amount)),
                // 2. The Edit IconButton
                IconButton(
                  icon: Icon(Icons.edit, color: theme.colorScheme.secondary),
                  onPressed: () => onEdit(income),
                  tooltip: 'Edit Item',
                ),
                // 3. The Delete IconButton
                IconButton(
                  icon: Icon(Icons.delete, color: theme.colorScheme.error),
                  onPressed: () => onDelete(income),
                  tooltip: 'Delete Item',
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
