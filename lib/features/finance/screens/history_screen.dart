import 'package:financial_calculator/features/finance/models/deleted_item.dart';// This import is crucial for accessing the 'amount' property
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// A screen that displays a list of recently deleted items and allows restoring them.
class HistoryScreen extends StatefulWidget {
  /// The list of items that have been deleted.
  final List<DeletedItem> deletedItems;

  /// A callback function to be executed when an item's restore button is pressed.
  final Function(DeletedItem) onRestore;

  const HistoryScreen({
    super.key,
    required this.deletedItems,
    required this.onRestore,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // A local copy of the list to allow for instant UI updates on this screen.
  late List<DeletedItem> _localDeletedItems;

  @override
  void initState() {
    super.initState();
    _localDeletedItems = widget.deletedItems;
  }

  @override
  Widget build(BuildContext context) {
    // Formatter to display the currency correctly
    final currencyFormat = NumberFormat.simpleCurrency(
      locale: Localizations.localeOf(context).toString(),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deleted Items'),
      ),
      body: _localDeletedItems.isEmpty
          ? const Center(
        child: Text(
          'The recycle bin is empty.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : ListView.builder(
        itemCount: _localDeletedItems.length,
        itemBuilder: (context, index) {
          final deletedItem = _localDeletedItems[index];
          // FIX: Cast the item to FinancialItem to access its properties safely.
          final FinancialItem item = deletedItem.item as FinancialItem;

          return ListTile(
            leading: Icon(item.icon),
            title: Text(item.name),
            // UPDATE: Display the category and the formatted amount in the subtitle.
            subtitle: Text(
              '${deletedItem.category.name.capitalize()} • ${currencyFormat.format(item.amount)}',
            ),
            trailing: ElevatedButton.icon(
              icon: const Icon(Icons.restore_from_trash),
              label: const Text('Restore'),
              onPressed: () {
                // 1. Call the callback function passed from the ExpenseScreen.
                widget.onRestore(deletedItem);

                // 2. Update the local UI by removing the item from this screen's list.
                setState(() {
                  _localDeletedItems.removeAt(index);
                });
              },
            ),
          );
        },
      ),
    );
  }
}

// Helper extension to capitalize the category name
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return "";
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
