import 'package:flutter/material.dart';
import '../../models/saving_item.dart';
import 'package:financial_calculator/l10n/app_localizations.dart'; // Fixed import path
import 'package:financial_calculator/core/utils/currency_helper.dart'; // Add this import

class SavingPanel extends StatelessWidget {
  final List<SavingItem> savings;
  final ValueChanged<SavingItem> onDelete;
  final ValueChanged<SavingItem> onEdit;
  final VoidCallback onAdd;
  final String? locale;
  final String? currencyCode;

  const SavingPanel({
    super.key,
    required this.savings,
    required this.onDelete,
    required this.onEdit,
    required this.onAdd,
    this.locale,
    this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);

    // Use provided locale or fallback to device locale
    final currentLocale = locale ?? CurrencyHelper.deviceLocale;
    final currencyFormat = CurrencyHelper.currencyFormat(
      currentLocale,
      currencyCode,
    );

    final double totalSavings =
        savings.fold(0.0, (sum, item) => sum + item.monthlyContribution);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.savings, color: Colors.orange[700]),
        title: Text(
          localizations?.savings ?? 'Savings',
          style: theme.textTheme.titleLarge,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (totalSavings > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  currencyFormat.format(totalSavings),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.orange[800],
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
        // --- START OF CHANGES ---
        children: <Widget>[
          if (savings.isEmpty)
            ListTile(
              title: Text(
                'No saving plans added yet.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurface
                      .withAlpha((255 * 0.6).round()),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: savings.length,
              itemBuilder: (context, index) {
                final saving = savings[index];
                String subtitleText = '';
                if (saving.type == SavingType.goalBased) {
                  if (saving.targetDateFormatted.isNotEmpty) {
                    subtitleText = saving.targetDateFormatted;
                  } else if (saving.timeToGoal.isNotEmpty) {
                    subtitleText = saving.timeToGoal;
                  }
                }

                return ListTile(
                  leading: Icon(saving.icon, color: Colors.orange[700]),
                  title: Text(
                    saving.name,
                    style: theme.textTheme.bodyMedium,
                  ),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.orange[100]!),
                        ),
                        child: Text(
                          currencyFormat.format(saving.monthlyContribution),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[800],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon:
                            Icon(Icons.delete, color: theme.colorScheme.error),
                        onPressed: () => onDelete(saving),
                        tooltip: localizations?.itemDeleted ?? 'Delete Item',
                      ),
                    ],
                  ),
                  onTap: () => onEdit(saving),
                );
              },
              separatorBuilder: (context, index) {
                return const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                );
              },
            ),
        ],
        // --- END OF CHANGES ---
      ),
    );
  }
}
