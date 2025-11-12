import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/expense_item.dart';
import '../../../../l10n/app_localizations.dart';

/// A widget that displays a list of expenses in an expandable panel.
///
/// This panel shows a summary of total expenses in its header and provides
/// functionality to add, edit, and delete expense items.
class ExpensePanel extends StatelessWidget {
  /// A list of [ExpenseItem]s to display.
  final List<ExpenseItem> expenses;

  /// A callback function triggered when an expense is deleted.
  final ValueChanged<ExpenseItem> onDelete;

  /// A callback function triggered when an expense is edited.
  final ValueChanged<ExpenseItem> onEdit;

  /// A callback function triggered when the add button is pressed.
  final VoidCallback onAdd;

  /// The locale used for currency formatting.
  final String? locale;

  const ExpensePanel({
    super.key,
    required this.expenses,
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

    // Calculate the total monthly expenses.
    final double totalExpenses = expenses.fold(0.0, (sum, item) => sum + item.monthlyPayment);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.receipt_long, color: theme.colorScheme.error),
        title: Text(localizations?.expenses ?? 'Expenses', style: theme.textTheme.titleLarge),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Display the total expenses if greater than zero.
            if (totalExpenses > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  currencyFormat.format(totalExpenses),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            // Add button to create a new expense.
            IconButton(
              icon: Icon(Icons.add_circle, color: theme.colorScheme.primary),
              onPressed: onAdd,
              tooltip: localizations?.addExpense ?? 'Add Expense',
            ),
            const SizedBox(width: 0),
          ],
        ),
        // Display a message if there are no expenses, otherwise show the list.
        children: expenses.isEmpty
            ? [const ListTile(title: Text('No expenses added yet.'))]
            : expenses.map((expense) {
          return ListTile(
            leading: Icon(expense.icon),
            title: Text(expense.name),
            // Show the payoff time for payoff-type expenses.
            subtitle: expense.isPayoff && expense.payoffTime.isNotEmpty
                ? Text(
              expense.payoffTime,
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            )
                : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  currencyFormat.format(expense.monthlyPayment),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                // Edit and delete buttons for each expense item.
                IconButton(
                  icon: Icon(Icons.edit, color: theme.colorScheme.secondary),
                  onPressed: () => onEdit(expense),
                  tooltip: 'Edit Item',
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: theme.colorScheme.error),
                  onPressed: () => onDelete(expense),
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
