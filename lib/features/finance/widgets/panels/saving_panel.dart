// lib/features/finance/widgets/panels/saving_panel.dart
import 'package:flutter/material.dart';
import '../../models/saving_item.dart';

/// A widget that displays a list of saving items in an expansion panel.
class SavingPanel extends StatelessWidget {
  /// The list of saving items to display.
  final List<SavingItem> savings;

  /// A callback function that is triggered when a user wants to delete an item.
  final ValueChanged<SavingItem> onDelete;

  const SavingPanel({
    super.key,
    required this.savings,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      child: ExpansionTile(
        leading: const Icon(Icons.savings, color: Colors.blue),
        title: const Text(
          'Savings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        children: savings.isEmpty
            ? [const ListTile(title: Text('No savings added yet.'))]
            : savings.map((saving) {
          return ListTile(
            leading: Icon(saving.icon),
            title: Text(saving.name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'R${saving.monthlyContribution.toStringAsFixed(2)} / month',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => onDelete(saving),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
