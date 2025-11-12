import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/saving_item.dart';
import '../../../../l10n/app_localizations.dart';

/// A widget that displays a list of saving plans in an expandable panel.
///
/// This panel shows a summary of total monthly savings in its header and provides
/// functionality to add, edit, and delete saving items.
class SavingPanel extends StatelessWidget {
  /// A list of [SavingItem]s to display.
  final List<SavingItem> savings;

  /// A callback function triggered when a saving item is deleted.
  final ValueChanged<SavingItem> onDelete;

  /// A callback function triggered when a saving item is edited.
  final ValueChanged<SavingItem> onEdit;

  /// A callback function triggered when the add button is pressed.
  final VoidCallback onAdd;

  /// The locale used for currency formatting.
  final String? locale;

  const SavingPanel({
    super.key,
    required this.savings,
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

    // Calculate the total monthly savings contribution.
    final double totalSavings =
    savings.fold(0.0, (sum, item) => sum + item.monthlyContribution);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.savings, color: Colors.green[700]),
        title: Text(localizations?.savings ?? 'Savings',
            style: theme.textTheme.titleLarge),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Display the total savings if greater than zero.
            if (totalSavings > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  currencyFormat.format(totalSavings),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.green[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            // Add button to create a new saving plan.
            IconButton(
              icon: Icon(Icons.add_circle, color: theme.colorScheme.primary),
              onPressed: onAdd,
              tooltip: localizations?.addSavingPlan ?? 'Add Saving Plan',
            ),
            const SizedBox(width: 0),
          ],
        ),
        // Display a message if there are no savings, otherwise show the list.
        children: savings.isEmpty
            ? [const ListTile(title: Text('No saving plans added yet.'))]
            : savings.map((saving) {
          // Determine the appropriate subtitle based on the saving type and its properties.
          String subtitleText = '';
          if (saving.type == SavingType.goalBased) {
            if (saving.targetDateFormatted.isNotEmpty) {
              subtitleText = saving.targetDateFormatted;
            } else if (saving.timeToGoal.isNotEmpty) {
              subtitleText = saving.timeToGoal;
            }
          }

          return ListTile(
            leading: Icon(saving.icon),
            title: Text(saving.name),
            // Display the determined subtitle if it's not empty.
            subtitle: subtitleText.isNotEmpty
                ? Text(
              subtitleText,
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
                  currencyFormat.format(saving.monthlyContribution),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                // Edit and delete buttons for each saving item.
                IconButton(
                  icon: Icon(Icons.edit,
                      color: theme.colorScheme.secondary),
                  onPressed: () => onEdit(saving),
                  tooltip: 'Edit Item',
                ),
                IconButton(
                  icon:
                  Icon(Icons.delete, color: theme.colorScheme.error),
                  onPressed: () => onDelete(saving),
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
