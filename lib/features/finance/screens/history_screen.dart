import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/financial_item.dart';
// --- FIX 1: Import Provider and your FinanceModel ---
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:provider/provider.dart';
// ---
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// A screen that displays a list of recently deleted items and allows restoring them.
// --- FIX 2: Convert to a StatelessWidget ---
// This screen no longer needs to manage its own state.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // --- FIX 3: Get data directly from the FinanceModel ---
    final financeModel = context.watch<FinanceModel>();
    final deletedItems = financeModel.deletedItems; // This is the unmodifiable list from the model.

    final currencyFormat = NumberFormat.simpleCurrency(
      locale: Localizations.localeOf(context).toString(),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deleted Items'),
      ),
      // --- FIX 4: Use the list from the model directly ---
      body: deletedItems.isEmpty
          ? const Center(
        child: Text(
          'The recycle bin is empty.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : ListView.builder(
        itemCount: deletedItems.length,
        itemBuilder: (context, index) {
          final deletedItem = deletedItems[index];
          final FinancialItem item = deletedItem.item;

          return ListTile(
            leading: Icon(item.icon),
            title: Text(item.name),
            subtitle: Text(
              '${deletedItem.category.name.capitalize()} • ${currencyFormat.format(item.amount)}',
            ),
            trailing: ElevatedButton.icon(
              icon: const Icon(Icons.restore_from_trash),
              label: const Text('Restore'),
              onPressed: () {
                // --- FIX 5: Call the model's method directly ---
                // Do not use setState or modify the list here.
                // Let the model handle the logic.
                financeModel.restoreItem(deletedItem);

                // Optionally, show a confirmation SnackBar.
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text('"${item.name}" restored.'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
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
