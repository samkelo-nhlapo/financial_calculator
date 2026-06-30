import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/core/widgets/glass_background.dart';
import 'package:financial_calculator/core/widgets/glass_container.dart';
import 'package:financial_calculator/core/widgets/themed_app_bar.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final financeModel = context.watch<FinanceModel>();
    final currencyCode = context.watch<LocalStorageService>().getCurrencyCode();
    final currencyFormat = CurrencyHelper.currencyFormat(
      CurrencyHelper.deviceLocale,
      currencyCode,
    );

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ThemedAppBar(
          title: l10n.deletedItems,
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: _buildDeletedItemsView(
            context,
            l10n,
            financeModel,
            currencyFormat,
          ),
        ),
      ),
    );
  }

  Widget _buildDeletedItemsView(
    BuildContext context,
    AppLocalizations l10n,
    FinanceModel financeModel,
    NumberFormat currencyFormat,
  ) {
    final deletedItems = financeModel.deletedItems;

    if (deletedItems.isEmpty) {
      return _buildDeletedEmptyState(context, l10n);
    }

    return ListView.separated(
      itemCount: deletedItems.length,
      itemBuilder: (context, index) {
        final deletedItem = deletedItems[index];
        final FinancialItem item = deletedItem.item;

        return GlassContainer(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: Icon(
              item.icon,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(item.name),
            subtitle: Text(
              '${_categoryLabel(l10n, deletedItem.category)} • ${currencyFormat.format(item.amount)}',
            ),
            trailing: FilledButton.icon(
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
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 12),
    );
  }

  Widget _buildDeletedEmptyState(BuildContext context, AppLocalizations l10n) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassContainer(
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
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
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
