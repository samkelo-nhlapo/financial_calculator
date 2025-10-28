import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/saving_item.dart';
import '../../../../l10n/app_localizations.dart';

class SavingPanel extends StatelessWidget {
  final List<SavingItem> savings;
  final ValueChanged<SavingItem> onDelete;
  final ValueChanged<SavingItem> onEdit;
  final VoidCallback onAdd;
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
          // Determine the correct subtitle text
          String subtitleText = '';
          if (saving.type == SavingType.goalBased) {
            // Prioritize showing the target date if it exists
            if (saving.targetDateFormatted.isNotEmpty) {
              subtitleText = saving.targetDateFormatted;
            }
            // Otherwise, show the calculated time to goal
            else if (saving.timeToGoal.isNotEmpty) {
              subtitleText = saving.timeToGoal;
            }
          }

          return ListTile(
            leading: Icon(saving.icon),
            title: Text(saving.name),
            // Use the determined subtitle text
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
                // This shows the CALCULATED or USER-ENTERED monthly contribution.
                Text(
                  currencyFormat.format(saving.monthlyContribution),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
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
