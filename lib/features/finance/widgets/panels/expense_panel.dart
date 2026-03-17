import 'package:flutter/material.dart';
import '../../models/expense_item.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/core/widgets/glass_container.dart';
import 'package:financial_calculator/core/widgets/action_icon.dart';

class ExpensePanel extends StatelessWidget {
  final List<ExpenseItem> expenses;
  final ValueChanged<ExpenseItem> onDelete;
  final ValueChanged<ExpenseItem> onEdit;
  final VoidCallback onAdd;
  final String? locale;
  final String? currencyCode;

  const ExpensePanel({
    super.key,
    required this.expenses,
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
    final currencyLocale = locale ?? CurrencyHelper.deviceLocale;
    final currencyFormat = CurrencyHelper.currencyFormat(
      currencyLocale,
      currencyCode,
    );

    final double totalExpenses =
        expenses.fold(0.0, (sum, item) => sum + item.monthlyEquivalent);
    final regularExpenses = expenses.where((item) => !item.isPayoff).toList();
    final payoffExpenses = expenses.where((item) => item.isPayoff).toList();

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

    final regularAccent = const Color(0xFFEF4444);
    final regularAccentText = const Color(0xFFB91C1C);
    final payoffAccent = const Color(0xFFF97316);
    final payoffAccentText = const Color(0xFFB45309);

    Widget buildSection({
      required String title,
      required String emptyMessage,
      required List<ExpenseItem> items,
      required IconData icon,
      required Color accent,
      required Color accentText,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
        child: GlassContainer(
          borderRadius: BorderRadius.circular(18),
          opacity: panelOpacity + (isDark ? 0.04 : 0.12),
          borderOpacity: panelBorderOpacity,
          tintColor: panelTint,
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    Icon(icon, size: 18, color: accent),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              if (items.isEmpty)
                ListTile(
                  title: Text(
                    emptyMessage,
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
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final expense = items[index];
                    final iconColor = expense.category?.color ?? accent;
                    return ListTile(
                      leading: Icon(expense.displayIcon, color: iconColor),
                      title: Text(expense.name),
                      subtitle:
                          expense.isPayoff && expense.payoffTime.isNotEmpty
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: accent.withOpacity(0.25),
                              ),
                            ),
                            child: Text(
                              currencyFormat.format(expense.monthlyPayment),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: accentText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ActionIcon(
                            icon: Icons.delete,
                            variant: ActionIconVariant.danger,
                            onPressed: () => onDelete(expense),
                            tooltip:
                                localizations?.itemDeleted ?? 'Delete Item',
                          ),
                        ],
                      ),
                      onTap: () => onEdit(expense),
                    );
                  },
                  separatorBuilder: (context, index) {
                    return Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                      color: theme.colorScheme.onSurface.withOpacity(0.08),
                    );
                  },
                ),
            ],
          ),
        ),
      );
    }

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
            leading: const Icon(Icons.receipt_long, color: Color(0xFFEF4444)),
            title: Text(
              localizations?.expenses ?? 'Expenses',
              style: theme.textTheme.titleLarge,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (totalExpenses > 0)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Text(
                      currencyFormat.format(totalExpenses),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: const Color(0xFFDC2626),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ActionIcon(
                  icon: Icons.add,
                  variant: ActionIconVariant.primary,
                  onPressed: onAdd,
                  tooltip: localizations?.addExpense ?? 'Add Expense',
                ),
                const SizedBox(width: 0),
              ],
            ),
            children: <Widget>[
              buildSection(
                title: localizations?.monthlyExpenses ?? 'Monthly expenses',
                emptyMessage:
                    localizations?.noMonthlyExpenses ??
                        'No monthly expenses yet.',
                items: regularExpenses,
                icon: Icons.receipt_long,
                accent: regularAccent,
                accentText: regularAccentText,
              ),
              buildSection(
                title: localizations?.payoffExpenses ?? 'Payoff expenses',
                emptyMessage:
                    localizations?.noPayoffExpenses ??
                        'No payoff expenses yet.',
                items: payoffExpenses,
                icon: Icons.credit_card,
                accent: payoffAccent,
                accentText: payoffAccentText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
