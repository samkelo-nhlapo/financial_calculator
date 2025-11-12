import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/deleted_item.dart'; // Import DeletedItem
import '../../models/financial_item.dart';
import '../../models/transaction_item.dart';
import '../../models/expense_item.dart';
import '../../models/saving_item.dart';


/// A dialog that displays a detailed, expandable tree view of the financial summary.
class SummaryDialog extends StatefulWidget {
  // --- FIX: The constructor is simplified ---
  // It now takes the raw lists and calculates the totals itself.
  final List<TransactionItem> incomes;
  final List<ExpenseItem> expenses;
  final List<SavingItem> savings;
  final List<DeletedItem> deletedItems; // Add the required parameter
  final String? locale;

  const SummaryDialog({
    super.key,
    required this.incomes,
    required this.expenses,
    required this.savings,
    required this.deletedItems, // Add to constructor
    this.locale,
  });

  @override
  State<SummaryDialog> createState() => _SummaryDialogState();
}

class _SummaryDialogState extends State<SummaryDialog> {
  late final NumberFormat _currencyFormat;

  // --- FIX: Totals are now calculated here ---
  late final double totalIncome;
  late final double totalExpenses;
  late final double totalSavings;
  late final double disposableIncome;

  @override
  void initState() {
    super.initState();
    _currencyFormat = NumberFormat.simpleCurrency(locale: widget.locale);

    // Calculate all totals within the dialog itself
    totalIncome = widget.incomes.fold(0, (sum, item) => sum + item.amount);
    totalExpenses = widget.expenses.fold(0, (sum, item) => sum + item.amount);
    totalSavings = widget.savings.fold(0, (sum, item) => sum + item.amount);
    disposableIncome = totalIncome - totalExpenses;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Financial Summary'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            // Income Tree Node
            _buildTree(
              title: 'Total Income',
              totalAmount: totalIncome,
              items: widget.incomes,
              color: Colors.green[700]!,
            ),
            const SizedBox(height: 8),

            // Expenses Tree Node
            _buildTree(
              title: 'Total Expenses',
              totalAmount: -totalExpenses, // Display as negative
              items: widget.expenses,
              color: Colors.red[700]!,
            ),
            const SizedBox(height: 8),

            // Savings Tree Node
            _buildTree(
              title: 'Total Savings',
              totalAmount: -totalSavings, // Display as negative
              items: widget.savings,
              color: Colors.orange[800]!,
            ),

            // --- You can optionally add a tree for deleted items here ---
            // if (widget.deletedItems.isNotEmpty) ...[
            //   const SizedBox(height: 8),
            //   _buildTree(
            //     title: 'Deleted Items',
            //     totalAmount: widget.deletedItems.fold(0, (sum, item) => sum + item.item.amount),
            //     items: widget.deletedItems.map((d) => d.item).toList(),
            //     color: Colors.grey[600]!,
            //   ),
            // ],

            const Divider(height: 24, thickness: 1.5),

            // Final Disposable Income Row
            _buildTotalRow(
              title: 'Disposable Income',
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
      key: PageStorageKey(title),
      initiallyExpanded: false,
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
