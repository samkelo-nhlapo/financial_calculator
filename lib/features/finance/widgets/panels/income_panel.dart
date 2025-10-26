// lib/features/finance/widgets/panels/income_panel.dart
import 'package:flutter/material.dart';
import '../../models/transaction_item.dart';

/// A widget that displays a list of income transactions in an expansion panel.
class IncomePanel extends StatelessWidget {
  /// The list of income items to display.
  final List<TransactionItem> incomes;

  /// A callback function that is triggered when a user wants to delete an item.
  final ValueChanged<TransactionItem> onDelete;

  const IncomePanel({
    super.key,
    required this.incomes,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      child: ExpansionTile(
        leading: const Icon(Icons.attach_money, color: Colors.green),
        title: const Text(
          'Incomes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        children: incomes.isEmpty
            ? [const ListTile(title: Text('No income added yet.'))]
            : incomes.map((income) {
          return ListTile(
            leading: Icon(income.icon),
            title: Text(income.name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'R${income.amount.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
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
