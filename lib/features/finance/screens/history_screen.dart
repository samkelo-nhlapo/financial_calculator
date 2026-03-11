import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final financeModel = context.watch<FinanceModel>();
    final localStorage = context.watch<LocalStorageService>();
    final deletedItems = financeModel.deletedItems;
    final currencyCode = localStorage.getCurrencyCode();

    final currencyFormat = CurrencyHelper.currencyFormat(
      CurrencyHelper.deviceLocale,
      currencyCode,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deletedItems),
      ),
      body: deletedItems.isEmpty
          ? _buildEmptyState(context, l10n)
          : ListView.builder(
              itemCount: deletedItems.length,
              itemBuilder: (context, index) {
                final deletedItem = deletedItems[index];
                final FinancialItem item = deletedItem.item;

                return ListTile(
                  leading: Icon(item.icon),
                  title: Text(item.name),
                  subtitle: Text(
                    '${_categoryLabel(l10n, deletedItem.category)} • ${currencyFormat.format(item.amount)}',
                  ),
                  trailing: ElevatedButton.icon(
                    icon: const Icon(Icons.restore_from_trash),
                    label: Text(l10n.restore),
                    onPressed: () {
                      financeModel.restoreItem(deletedItem);

                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(l10n.itemRestored(item.name)),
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

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.recycleBinEmpty,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.backToOverview),
            ),
          ],
        ),
      ),
    );
  }

  String _categoryLabel(AppLocalizations l10n, Category category) {
    switch (category) {
      case Category.income:
        return l10n.income;
      case Category.expense:
        return l10n.expenses;
      case Category.saving:
        return l10n.savings;
    }
  }
}
