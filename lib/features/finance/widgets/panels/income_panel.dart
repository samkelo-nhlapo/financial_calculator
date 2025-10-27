import 'package:flutter/material.dart';
import '../../models/transaction_item.dart';
import '../../../../l10n/app_localizations.dart';class IncomePanel extends StatelessWidget {
  final List<TransactionItem> incomes;
  final Function(TransactionItem) onDelete;
  final VoidCallback onAdd;

  const IncomePanel({
    super.key,
    required this.incomes,
    required this.onDelete,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);

    // Calculate the total of all income amounts.
    final double totalIncomes = incomes.fold(
      0.0,
          (sum, item) => sum + item.amount,
    );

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
            // Display the calculated total if it's greater than zero.
            if (totalIncomes > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  'R${totalIncomes.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.green[800], // Use a matching green color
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
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('R${income.amount.toStringAsFixed(2)}'),
                IconButton(
                  icon: Icon(Icons.delete, color: theme.colorScheme.error),
                  onPressed: () => onDelete(income),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
