// lib/features/finance/screens/history_screen.dart
import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../models/category.dart';
import '../models/deleted_item.dart'; // FIX: Add the missing import
import '../models/expense_item.dart';
import '../models/saving_item.dart';
import '../models/transaction_item.dart';

// --- History Screen Widget ---
class HistoryScreen extends StatefulWidget {
  final AppLocalizations l10n;
  final List<DeletedItem> deletedItems;
  final Function(DeletedItem) onUndo;
  final Function(DeletedItem) onDeletePermanently;

  const HistoryScreen({
    super.key,
    required this.l10n,
    required this.deletedItems,
    required this.onUndo,
    required this.onDeletePermanently,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _getItemName(Object item) {
    if (item is TransactionItem) return item.name;
    if (item is ExpenseItem) return item.name;
    if (item is SavingItem) return item.name;
    return 'Unknown Item';
  }

  IconData _getCategoryIcon(Category category) {
    switch (category) {
      case Category.income:
        return Icons.account_balance_wallet_outlined;
      case Category.expense:
        return Icons.receipt_long_outlined;
      case Category.saving:
        return Icons.savings_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.l10n.deletionHistory),
      ),
      body: widget.deletedItems.isEmpty
          ? Center(child: Text(widget.l10n.noDeletedItems))
          : ListView.builder(
        itemCount: widget.deletedItems.length,
        itemBuilder: (context, index) {
          // Defensive check in case the list is modified during a rebuild
          if (index >= widget.deletedItems.length) {
            return const SizedBox.shrink();
          }

          final deletedItem = widget.deletedItems[index];
          return ListTile(
            leading: Icon(_getCategoryIcon(deletedItem.category)),
            title: Text(_getItemName(deletedItem.item)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.undo, color: Colors.blue),
                  tooltip: widget.l10n.restoreItem,
                  onPressed: () {
                    // This is correct: notify parent, then pop the screen.
                    widget.onUndo(deletedItem);
                    if (mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                  tooltip: widget.l10n.deletePermanently,
                  onPressed: () {
                    // The parent is the source of truth and will trigger the rebuild.
                    widget.onDeletePermanently(deletedItem);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
