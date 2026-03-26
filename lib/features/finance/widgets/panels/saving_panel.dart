import 'package:flutter/material.dart';
import '../../models/saving_item.dart';
import 'package:financial_calculator/l10n/app_localizations.dart'; // Fixed import path
import 'package:financial_calculator/core/utils/currency_helper.dart'; // Add this import
import 'package:financial_calculator/core/widgets/glass_container.dart';
import 'package:financial_calculator/core/widgets/action_icon.dart';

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

    final tileTheme = theme.copyWith(
      expansionTileTheme: theme.expansionTileTheme.copyWith(
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
      ),
    );

    final isDark = theme.brightness == Brightness.dark;
    final panelOpacity = isDark ? 0.14 : 0.24;
    final panelBorderOpacity = isDark ? 0.28 : 0.45;
    final panelTint = isDark ? null : theme.colorScheme.surface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: GlassContainer(
        borderRadius: BorderRadius.circular(24),
        opacity: panelOpacity,
        borderOpacity: panelBorderOpacity,
        tintColor: panelTint,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Theme(
          data: tileTheme,
          child: ExpansionTile(
            leading: const Icon(Icons.savings, color: Color(0xFFF59E0B)),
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
                        color: const Color(0xFFB45309),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ActionIcon(
                  icon: Icons.add,
                  variant: ActionIconVariant.primary,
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
                      leading:
                          Icon(saving.icon, color: const Color(0xFFF59E0B)),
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
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B).withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(
                                  0xFFF59E0B,
                                ).withValues(alpha: 0.25),
                              ),
                            ),
                            child: Text(
                              currencyFormat.format(saving.monthlyContribution),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ActionIcon(
                            icon: Icons.delete,
                            variant: ActionIconVariant.danger,
                            onPressed: () => onDelete(saving),
                            tooltip:
                                localizations?.itemDeleted ?? 'Delete Item',
                          ),
                        ],
                      ),
                      onTap: () => onEdit(saving),
                    );
                  },
                  separatorBuilder: (context, index) {
                    return Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.08),
                    );
                  },
                ),
            ],
            // --- END OF CHANGES ---
          ),
        ),
      ),
    );
  }
}
