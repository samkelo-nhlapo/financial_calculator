import 'package:flutter/material.dart';
import '../../models/expense_item.dart';
import '../../../../l10n/app_localizations.dart';

/// A widget that displays a list of expense items in an expansion panel.
class ExpensePanel extends StatelessWidget {
  /// The list of expense items to display.
  final List<ExpenseItem> expenses;

  /// A callback function that is triggered when a user wants to delete an item.
  final ValueChanged<ExpenseItem> onDelete;
  final VoidCallback onAdd;

  const ExpensePanel({
    super.key,
    required this.expenses,
    required this.onDelete,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);

    // FIX 1: Calculate the total of all monthly expenses.
    final double totalExpenses = expenses.fold(
      0.0,
          (sum, item) => sum + item.monthlyPayment,
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.receipt_long, color: theme.colorScheme.error),
        title: Text(
          localizations?.expenses ?? 'Expenses',
          style: theme.textTheme.titleLarge,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // FIX 2: Display the calculated total.
            // We only show the total if it's greater than zero.
            if (totalExpenses > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  'R${totalExpenses.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            IconButton(
              icon: Icon(Icons.add_circle, color: theme.colorScheme.primary),
              onPressed: onAdd,
              tooltip: localizations?.addExpense ?? 'Add Expense',
            ),
            const SizedBox(width: 0),
          ],
        ),
        children: expenses.isEmpty
            ? [const ListTile(title: Text('No expenses added yet.'))]
            : expenses.map((expense) {
          return ListTile(
            leading: Icon(expense.icon),
            title: Text(expense.name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'R${expense.monthlyPayment.toStringAsFixed(2)} / month',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon:
                  Icon(Icons.delete, color: theme.colorScheme.error),
                  onPressed: () => onDelete(expense),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
