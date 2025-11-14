import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final financeModel = context.watch<FinanceModel>();
    final deletedItems = financeModel.deletedItems;

    final currencyFormat = NumberFormat.simpleCurrency(
      locale: Localizations.localeOf(context).toString(),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deleted Items'),
      ),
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
                      financeModel.restoreItem(deletedItem);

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

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return "";
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
