import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// A dialog that displays a detailed, expandable tree view of the financial summary.
class SummaryDialog extends StatefulWidget {
  final List<FinancialItem> incomes;
  final List<FinancialItem> expenses;
  final List<FinancialItem> savings;
  final double totalIncome;
  final double totalExpenses;
  final double totalSavings;
  final double disposableIncome;
  final String? locale;

  const SummaryDialog({
    super.key,
    required this.incomes,
    required this.expenses,
    required this.savings,
    required this.totalIncome,
    required this.totalExpenses,
    required this.totalSavings,
    required this.disposableIncome,
    this.locale,
  });

  @override
  State<SummaryDialog> createState() => _SummaryDialogState();
}

class _SummaryDialogState extends State<SummaryDialog> {
  late final NumberFormat _currencyFormat;

  @override
  void initState() {
    super.initState();
    _currencyFormat = NumberFormat.simpleCurrency(locale: widget.locale);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Financial Summary'),
      // Use SizedBox to constrain the height of the dialog
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            // Income Tree Node
            _buildTree(
              title: 'Total Income',
              totalAmount: widget.totalIncome,
              items: widget.incomes,
              color: Colors.green[700]!,
            ),
            const SizedBox(height: 8),

            // Expenses Tree Node
            _buildTree(
              title: 'Total Expenses',
              totalAmount: -widget.totalExpenses, // Display as negative
              items: widget.expenses,
              color: Colors.red[700]!,
            ),
            const SizedBox(height: 8),

            // Savings Tree Node
            _buildTree(
              title: 'Total Savings',
              totalAmount: -widget.totalSavings, // Display as negative
              items: widget.savings,
              color: Colors.orange[800]!,
            ),

            const Divider(height: 24, thickness: 1.5),

            // Final Disposable Income Row
            _buildTotalRow(
              title: 'Disposable Income',
              amount: widget.disposableIncome,
              color: widget.disposableIncome >= 0
                  ? theme.colorScheme.primary
                  : theme.colorScheme.error,
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: const Text('CLOSE'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }

  /// Builds an expandable tree node for a category (Income, Expenses, Savings).
  Widget _buildTree({
    required String title,
    required double totalAmount,
    required List<FinancialItem> items,
    required Color color,
  }) {
    return ExpansionTile(
      // Use a key to maintain state if the list rebuilds
      key: PageStorageKey(title),
      initiallyExpanded: false, // Start collapsed
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
          Text(
            _currencyFormat.format(totalAmount),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      children: items.isEmpty
          ? [const ListTile(title: Text('No items in this category.'))]
          : items.map((item) => _buildItemTile(item)).toList(),
    );
  }

  /// Builds a ListTile for an individual financial item within the tree.
  Widget _buildItemTile(FinancialItem item) {
    return ListTile(
      leading: Icon(item.icon, size: 20),
      title: Text(item.name, style: Theme.of(context).textTheme.bodyMedium),
      trailing: Text(
        _currencyFormat.format(item.amount),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
      ),
      dense: true,
    );
  }

  /// Builds the final, non-expandable total row for Disposable Income.
  Widget _buildTotalRow({
    required String title,
    required double amount,
    required Color color,
  }) {
    final textStyle = Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold);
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
