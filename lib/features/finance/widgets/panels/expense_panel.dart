import 'package:flutter/material.dart';
import '../../models/expense_item.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/core/widgets/glass_container.dart';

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
        expenses.fold(0.0, (sum, item) => sum + item.monthlyPayment);

    final tileTheme = theme.copyWith(
      expansionTileTheme: theme.expansionTileTheme.copyWith(
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: GlassContainer(
        borderRadius: BorderRadius.circular(24),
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
                IconButton(
                  icon: Icon(Icons.add_circle, color: theme.colorScheme.primary),
                  onPressed: onAdd,
                  tooltip: localizations?.addExpense ?? 'Add Expense',
                ),
                const SizedBox(width: 0),
              ],
            ),
            // --- START OF CHANGES ---
            children: <Widget>[
              if (expenses.isEmpty)
                ListTile(
                  title: Text(
                    'No expenses added yet.',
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
                  itemCount: expenses.length,
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    return ListTile(
                      leading: Icon(expense.icon,
                          color: const Color(0xFFEF4444)),
                      title: Text(expense.name),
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  const Color(0xFFEF4444).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFEF4444)
                                    .withOpacity(0.25),
                              ),
                            ),
                            child: Text(
                              currencyFormat.format(expense.monthlyPayment),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB91C1C),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(Icons.delete,
                                color: theme.colorScheme.error),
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
            // --- END OF CHANGES ---
          ),
        ),
      ),
    );
  }
}
