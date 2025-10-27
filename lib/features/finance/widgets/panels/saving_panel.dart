import 'package:flutter/material.dart';
import '../../models/saving_item.dart';import '../../../../l10n/app_localizations.dart';

/// A widget that displays a list of saving items in an expansion panel.
class SavingPanel extends StatelessWidget {
  /// The list of saving items to display.
  final List<SavingItem> savings;

  /// A callback function that is triggered when a user wants to delete an item.
  final ValueChanged<SavingItem> onDelete;
  final VoidCallback onAdd;

  const SavingPanel({
    super.key,
    required this.savings,
    required this.onDelete,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);

    // Calculate the total of all monthly saving contributions.
    final double totalSavings = savings.fold(
      0.0,
          (sum, item) => sum + item.monthlyContribution,
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.savings, color: Colors.green[700]),
        title: Text(
          localizations?.savings ?? 'Savings',
          style: theme.textTheme.titleLarge,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Display the calculated total if it's greater than zero.
            if (totalSavings > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  'R${totalSavings.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.green[800], // Use a matching green color
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            IconButton(
              icon: Icon(Icons.add_circle, color: theme.colorScheme.primary),
              onPressed: onAdd,
              tooltip: localizations?.addSavingPlan ?? 'Add Saving Plan',
            ),
            const SizedBox(width: 0),
          ],
        ),
        children: savings.isEmpty
            ? [const ListTile(title: Text('No saving plans added yet.'))]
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
                  icon: Icon(Icons.delete, color: theme.colorScheme.error),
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
