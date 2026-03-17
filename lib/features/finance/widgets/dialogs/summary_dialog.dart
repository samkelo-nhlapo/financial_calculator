import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:financial_calculator/l10n/app_localizations.dart';
import '../../models/deleted_item.dart';
import '../../models/financial_item.dart';
import '../../models/transaction_item.dart';
import '../../models/expense_item.dart';
import '../../models/saving_item.dart';
import '../../services/finance_service.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/core/widgets/glass_dialog.dart';

class SummaryDialog extends StatefulWidget {
  final List<TransactionItem> incomes;
  final List<ExpenseItem> expenses;
  final List<SavingItem> savings;
  final List<DeletedItem> deletedItems;
  final String? locale;
  final String? currencyCode;

  const SummaryDialog({
    super.key,
    required this.incomes,
    required this.expenses,
    required this.savings,
    required this.deletedItems,
    this.locale,
    this.currencyCode,
  });

  @override
  State<SummaryDialog> createState() => _SummaryDialogState();
}

class _SummaryDialogState extends State<SummaryDialog> {
  late final NumberFormat _currencyFormat;
  final FinanceService _financeService = FinanceService();

  late final double totalIncome;
  late final double totalExpenses;
  late final double totalSavings;
  late final double disposableIncome;

  @override
  void initState() {
    super.initState();
    final locale = widget.locale ?? CurrencyHelper.deviceLocale;
    _currencyFormat =
        CurrencyHelper.currencyFormat(locale, widget.currencyCode);

    totalIncome = _financeService.calculateTotal(widget.incomes);
    totalExpenses =
        _financeService.calculateTotalMonthlyExpenses(widget.expenses);
    totalSavings = _financeService.calculateTotalMonthlySavings(widget.savings);
    disposableIncome = _financeService.calculateDisposableIncome(
      totalIncome: totalIncome,
      totalMonthlyExpenses: totalExpenses,
      totalMonthlySavings: totalSavings,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return GlassDialog(
      title: Text(l10n?.financialSummary ?? 'Financial Summary'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            _buildTree(
              title: l10n?.income ?? 'Income',
              totalAmount: totalIncome,
              items: widget.incomes,
              color: Colors.green[700]!,
            ),
            const SizedBox(height: 8),
            _buildTree(
              title: l10n?.expenses ?? 'Expenses',
              totalAmount: -totalExpenses,
              items: widget.expenses,
              color: Colors.red[700]!,
            ),
            const SizedBox(height: 8),
            _buildTree(
              title: l10n?.savings ?? 'Savings',
              totalAmount: -totalSavings,
              items: widget.savings,
              color: Colors.orange[800]!,
            ),
            const Divider(height: 24, thickness: 1.5),
            _buildTotalRow(
              title: l10n?.disposableIncome ?? 'Disposable Income',
              amount: disposableIncome,
              color: disposableIncome >= 0
                  ? theme.colorScheme.primary
                  : theme.colorScheme.error,
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: Text((l10n?.cancel ?? 'CLOSE').toUpperCase()),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }

  Widget _buildTree({
    required String title,
    required double totalAmount,
    required List<FinancialItem> items,
    required Color color,
  }) {
    return ExpansionTile(
      key: PageStorageKey(title),
      initiallyExpanded: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      collapsedShape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text(
            _currencyFormat.format(totalAmount),
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      children: items.isEmpty
          ? [
              ListTile(
                title: Text(
                  AppLocalizations.of(context)?.noItemsInCategory ??
                      'No items in this category.',
                ),
              ),
            ]
          : items.map((item) => _buildItemTile(item)).toList(),
    );
  }

  Widget _buildItemTile(FinancialItem item) {
    final icon = item is ExpenseItem ? item.displayIcon : item.icon;
    final iconColor = item is ExpenseItem ? item.category?.color : null;
    final amount = item is ExpenseItem ? item.monthlyEquivalent : item.amount;
    return ListTile(
      leading: Icon(icon, size: 20, color: iconColor),
      title: Text(item.name, style: Theme.of(context).textTheme.bodyMedium),
      trailing: Text(
        _currencyFormat.format(amount),
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(fontWeight: FontWeight.w500),
      ),
      dense: true,
    );
  }

  Widget _buildTotalRow({
    required String title,
    required double amount,
    required Color color,
  }) {
    final textStyle = Theme.of(context)
        .textTheme
        .titleMedium
        ?.copyWith(fontWeight: FontWeight.bold);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: textStyle),
          Text(
            _currencyFormat.format(amount),
            style: textStyle?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
