// lib/features/finance/widgets/panels/expense_panel.dart
import 'package:flutter/material.dart';
import '../../models/expense_item.dart';

/// A widget that displays a list of expense items in an expansion panel.
class ExpensePanel extends StatelessWidget {
  /// The list of expense items to display.
  final List<ExpenseItem> expenses;

  /// A callback function that is triggered when a user wants to delete an item.
  final ValueChanged<ExpenseItem> onDelete;

  const ExpensePanel({
    super.key,
    required this.expenses,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      child: ExpansionTile(
        leading: const Icon(Icons.receipt_long, color: Colors.red),
        title: const Text(
          'Expenses',
          style: TextStyle(fontWeight: FontWeight.bold),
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
                  icon: const Icon(Icons.delete, color: Colors.red),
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
