import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/transaction_item.dart';
import '../../../../l10n/app_localizations.dart';

/// A widget that displays a list of income transactions in an expandable panel.
///
/// This panel shows a summary of total income in its header and provides
/// functionality to add, edit, and delete income items.
class IncomePanel extends StatelessWidget {
  /// A list of [TransactionItem]s representing incomes to display.
  final List<TransactionItem> incomes;

  /// A callback function triggered when an income item is deleted.
  final Function(TransactionItem) onDelete;

  /// A callback function triggered when an income item is edited.
  final Function(TransactionItem) onEdit;

  /// A callback function triggered when the add button is pressed.
  final VoidCallback onAdd;

  /// The locale used for currency formatting.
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

    // Calculate the total income.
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
            // Display the total income if greater than zero.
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
            // Add button to create a new income item.
            IconButton(
              icon: Icon(Icons.add_circle, color: theme.colorScheme.primary),
              onPressed: onAdd,
              tooltip: localizations?.addIncome ?? 'Add Income',
            ),
            const SizedBox(width: 0),
          ],
        ),
        // Display a message if there are no incomes, otherwise show the list.
        children: incomes.isEmpty
            ? [const ListTile(title: Text('No income items yet.'))]
            : incomes.map((income) {
          return ListTile(
            title: Text(income.name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(currencyFormat.format(income.amount)),
                // Edit and delete buttons for each income item.
                IconButton(
                  icon: Icon(Icons.edit, color: theme.colorScheme.secondary),
                  onPressed: () => onEdit(income),
                  tooltip: 'Edit Item',
                ),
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
