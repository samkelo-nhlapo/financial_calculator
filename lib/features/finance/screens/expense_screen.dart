import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/features/finance/services/pdf_service.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

// --- Import Notification Service & Timezone ---
import 'package:financial_calculator/core/services/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/config/app_metadata.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/theme_service.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/widgets/glass_background.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/glass_dialog.dart';
import '../../../core/widgets/themed_app_bar.dart';
import '../models/expense_item.dart';
import '../models/saving_item.dart';
import '../models/transaction_item.dart';

// Import Dialogs and Panels
import '../widgets/dialogs/add_expense_dialog.dart';
import '../widgets/dialogs/add_item_dialog.dart';
import '../widgets/dialogs/add_saving_dialog.dart';
import '../widgets/dialogs/summary_dialog.dart';
import '../widgets/panels/expense_panel.dart';
import '../widgets/panels/income_panel.dart';
import '../widgets/panels/saving_panel.dart';
import '../widgets/result_card.dart';

// Import Screens
import 'calculator_screen.dart';
import 'history_screen.dart';
import 'monthly_history_screen.dart';
import 'package:financial_calculator/features/settings/screens/settings_screen.dart';

enum _FinanceDestination {
  calculator,
  overview,
  monthlyHistory,
}

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({
    super.key,
    this.notificationService,
  });

  final NotificationService? notificationService;

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  _FinanceDestination _selectedDestination = _FinanceDestination.overview;

  NotificationService get _notificationService =>
      widget.notificationService ?? NotificationService();

  Future<void> _showMessageDialog({
    required String title,
    required String message,
  }) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => GlassDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.closeAction),
          ),
        ],
      ),
    );
  }

  Future<void> _sharePdfReport() async {
    final messenger = ScaffoldMessenger.of(context);
    final model = Provider.of<FinanceModel>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = CurrencyHelper.deviceLocale;
    final currencyCode = context.read<LocalStorageService>().getCurrencyCode();

    if (kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      await _showMessageDialog(
        title: l10n.shareUnavailableTitle,
        message: l10n.shareUnavailableOnPlatform,
      );
      return;
    }

    final hasReportData = model.incomes.isNotEmpty ||
        model.expenses.isNotEmpty ||
        model.savings.isNotEmpty ||
        model.deletedItems.isNotEmpty;
    if (!hasReportData) {
      await _showMessageDialog(
        title: l10n.reportEmptyTitle,
        message: l10n.reportEmptyMessage,
      );
      return;
    }

    messenger.showSnackBar(
      SnackBar(content: Text(l10n.generatingPdfReport)),
    );

    final pdfService = PdfService(
      incomes: model.incomes,
      expenses: model.expenses,
      savings: model.savings,
      deletedItems: model.deletedItems,
      totalIncome: model.totalIncome,
      totalExpenses: model.totalExpenses,
      totalSavings: model.totalSavings,
      disposableIncome: model.disposableIncome,
      locale: currentLocale,
      currencyCode: currencyCode,
      l10n: l10n,
    );

    try {
      final filePath = await pdfService.generatePdf();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(filePath)],
          text: l10n.reportShareText,
        ),
      );
    } catch (e) {
      messenger.hideCurrentSnackBar();
      await _showMessageDialog(
        title: l10n.reportExportFailedTitle,
        message: l10n.errorGeneratingOrSharingPdf('$e'),
      );
    }
  }

  void _openDeletedItemsScreen() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const HistoryScreen()));
  }

  void _openSettingsScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  int get _selectedDestinationIndex =>
      _FinanceDestination.values.indexOf(_selectedDestination);

  void _selectDestination(int index) {
    setState(() {
      _selectedDestination = _FinanceDestination.values[index];
    });
  }

  void _handleHorizontalTabDrag(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final selectedIndex = _selectedDestinationIndex;

    if (velocity < -400 &&
        selectedIndex < _FinanceDestination.values.length - 1) {
      _selectDestination(selectedIndex + 1);
    } else if (velocity > 400 && selectedIndex > 0) {
      _selectDestination(selectedIndex - 1);
    }
  }

  String _titleForDestination(AppLocalizations l10n) {
    switch (_selectedDestination) {
      case _FinanceDestination.calculator:
        return l10n.calculator;
      case _FinanceDestination.overview:
        return AppMetadata.appName;
      case _FinanceDestination.monthlyHistory:
        return l10n.monthlyHistory;
    }
  }

  void _showSummaryDialog() {
    final model = Provider.of<FinanceModel>(context, listen: false);
    final locale = CurrencyHelper.deviceLocale;
    final currencyCode = context.read<LocalStorageService>().getCurrencyCode();

    showDialog(
      context: context,
      builder: (_) => SummaryDialog(
        incomes: model.incomes,
        expenses: model.expenses,
        savings: model.savings,
        deletedItems: model.deletedItems,
        locale: locale,
        currencyCode: currencyCode,
      ),
    );
  }

  Future<void> _syncNotificationForIncome(
    TransactionItem item, {
    bool showSuccessMessage = false,
  }) async {
    if (item.incomeDate == null || item.frequency == IncomeFrequency.none) {
      await _cancelNotificationForIncome(item);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;

    try {
      final reminderDays =
          context.read<LocalStorageService>().getRecurringIncomeReminderDays();
      final notificationBody = reminderDays == 1
          ? l10n.notificationIncomeDueTomorrow(item.name)
          : l10n.notificationIncomeDueInDays(item.name, reminderDays);
      final scheduled = await _notificationService.scheduleIncomeReminder(
        NotificationService.notificationIdFor(item.id),
        tz.TZDateTime.from(item.incomeDate!, tz.local),
        frequency: item.frequency,
        reminderDays: reminderDays,
        notificationTitle: l10n.notificationUpcomingIncomeTitle,
        notificationBody: notificationBody,
      );

      if (!mounted || !scheduled) {
        if (!mounted) {
          return;
        }
        await _showMessageDialog(
          title: l10n.reminderNotScheduledTitle,
          message: l10n.reminderCouldNotScheduleForItem(item.name),
        );
        return;
      }

      if (showSuccessMessage) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.reminderSetForItem(item.name)),
          ),
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      await _showMessageDialog(
        title: l10n.reminderFailedTitle,
        message: l10n.reminderFailed('$error'),
      );
    }
  }

  Future<void> _cancelNotificationForIncome(TransactionItem item) async {
    try {
      await _notificationService.cancelNotification(
        NotificationService.notificationIdFor(item.id),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context)!;
      await _showMessageDialog(
        title: l10n.reminderFailedTitle,
        message: l10n.reminderFailed('$error'),
      );
    }
  }

  Future<void> _handleAddIncome(TransactionItem item) async {
    await context.read<FinanceModel>().addIncome(item);
    await _syncNotificationForIncome(item, showSuccessMessage: true);
  }

  Future<void> _handleUpdateIncome(
    TransactionItem oldItem,
    TransactionItem newItem,
  ) async {
    await context.read<FinanceModel>().updateItem(oldItem, newItem);
    await _syncNotificationForIncome(newItem);
  }

  Future<void> _handleDeleteIncome(TransactionItem item) async {
    await context.read<FinanceModel>().deleteIncome(item);
    await _cancelNotificationForIncome(item);
  }

  void _addItem<T extends FinancialItem>({
    required String title,
    required Future<void> Function(T) onSave,
  }) {
    final locale = CurrencyHelper.deviceLocale;
    final currencyCode = context.read<LocalStorageService>().getCurrencyCode();

    if (T == ExpenseItem) {
      showDialog(
        context: context,
        builder: (_) => AddExpenseDialog(
          title: title,
          onSave: (item) => onSave(item as T),
          locale: locale,
          currencyCode: currencyCode,
        ),
      );
    } else if (T == SavingItem) {
      showDialog(
        context: context,
        builder: (_) => AddSavingDialog(
          title: title,
          onSave: (item) => onSave(item as T),
          locale: locale,
          currencyCode: currencyCode,
        ),
      );
    } else {
      // --- FIX: Handle TransactionItem with new date logic ---
      showDialog(
        context: context,
        builder: (_) => AddItemDialog(
          title: title,
          currencyCode: currencyCode,
          onSave: (name, amount, frequency, date) async {
            final item = TransactionItem(
              name: name,
              icon: Icons.attach_money,
              amount: amount,
              frequency: frequency,
              incomeDate: date,
            );
            await onSave(item as T);
          },
          locale: locale,
        ),
      );
    }
  }

  void _editItem<T extends FinancialItem>({
    required String title,
    required T itemToEdit,
    required Future<void> Function(FinancialItem, FinancialItem) onSave,
  }) {
    final locale = CurrencyHelper.deviceLocale;
    final currencyCode = context.read<LocalStorageService>().getCurrencyCode();

    if (itemToEdit is ExpenseItem) {
      showDialog(
        context: context,
        builder: (_) => AddExpenseDialog(
          title: title,
          item: itemToEdit,
          onSave: (newItem) => onSave(itemToEdit, newItem),
          locale: locale,
          currencyCode: currencyCode,
        ),
      );
    } else if (itemToEdit is SavingItem) {
      showDialog(
        context: context,
        builder: (_) => AddSavingDialog(
          title: title,
          item: itemToEdit,
          onSave: (newItem) => onSave(itemToEdit, newItem),
          locale: locale,
          currencyCode: currencyCode,
        ),
      );
    } else if (itemToEdit is TransactionItem) {
      // --- FIX: Handle TransactionItem with new date logic ---
      showDialog(
        context: context,
        builder: (_) => AddItemDialog(
          title: title,
          initialName: itemToEdit.name,
          initialAmount: itemToEdit.amount,
          initialFrequency: itemToEdit.frequency,
          initialDate: itemToEdit.incomeDate,
          currencyCode: currencyCode,
          onSave: (name, amount, frequency, date) async {
            final newItem = TransactionItem(
              id: itemToEdit.id,
              name: name,
              icon: itemToEdit.icon,
              amount: amount,
              createdAt: itemToEdit.createdAt,
              frequency: frequency,
              incomeDate: date,
            );
            await onSave(itemToEdit, newItem);
          },
          locale: locale,
        ),
      );
    }
  }

  Widget _buildOverviewBody({
    required AppLocalizations l10n,
    required FinanceModel model,
    required String locale,
    required String? currencyCode,
  }) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const SizedBox(height: 10),
        IncomePanel(
          incomes: model.incomes,
          onAdd: () => _addItem<TransactionItem>(
            title: l10n.addIncome,
            onSave: (item) => _handleAddIncome(item),
          ),
          onDelete: (item) => _handleDeleteIncome(item),
          onEdit: (item) => _editItem<TransactionItem>(
            title: l10n.editIncome,
            itemToEdit: item,
            onSave: (oldItem, newItem) => _handleUpdateIncome(
              oldItem as TransactionItem,
              newItem as TransactionItem,
            ),
          ),
          locale: locale,
          currencyCode: currencyCode,
        ),
        const SizedBox(height: 16),
        ExpensePanel(
          expenses: model.expenses,
          onAdd: () => _addItem<ExpenseItem>(
            title: l10n.addExpense,
            onSave: (item) => model.addExpense(item),
          ),
          onDelete: (item) => model.deleteExpense(item),
          onEdit: (item) => _editItem<ExpenseItem>(
            title: l10n.editExpense,
            itemToEdit: item,
            onSave: model.updateItem,
          ),
          locale: locale,
          currencyCode: currencyCode,
        ),
        const SizedBox(height: 16),
        SavingPanel(
          savings: model.savings,
          onAdd: () => _addItem<SavingItem>(
            title: l10n.addSaving,
            onSave: (item) => model.addSaving(item),
          ),
          onDelete: (item) => model.deleteSaving(item),
          onEdit: (item) => _editItem<SavingItem>(
            title: l10n.editSaving,
            itemToEdit: item,
            onSave: model.updateItem,
          ),
          locale: locale,
          currencyCode: currencyCode,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildBottomNavigation({
    required AppLocalizations l10n,
    required FinanceModel model,
    required String locale,
    required String? currencyCode,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ResultCard(
              amount: model.disposableIncome,
              isPositive: model.disposableIncome >= 0,
              locale: locale,
              currencyCode: currencyCode,
              onTap: _showSummaryDialog,
              compact: true,
            ),
            const SizedBox(height: 8),
            GlassContainer(
              borderRadius: BorderRadius.circular(24),
              blur: 20,
              opacity: 0.16,
              borderOpacity: 0.28,
              child: NavigationBar(
                height: 64,
                selectedIndex: _selectedDestinationIndex,
                onDestinationSelected: _selectDestination,
                backgroundColor: Colors.transparent,
                elevation: 0,
                indicatorColor: colorScheme.primary.withValues(alpha: 0.18),
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.calculate_outlined),
                    selectedIcon: const Icon(Icons.calculate),
                    label: l10n.calculator,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.account_balance_wallet_outlined),
                    selectedIcon: const Icon(Icons.account_balance_wallet),
                    label: l10n.overview,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.calendar_month_outlined),
                    selectedIcon: const Icon(Icons.calendar_month),
                    label: l10n.monthlyHistory,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeService = Provider.of<ThemeService>(context);
    final locale = CurrencyHelper.deviceLocale;
    final currencyCode = context.watch<LocalStorageService>().getCurrencyCode();

    return GlassBackground(
      child: Consumer<FinanceModel>(
        builder: (context, model, child) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            appBar: ThemedAppBar(
              title: _titleForDestination(l10n),
              actions: [
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'share':
                        _sharePdfReport();
                        break;
                      case 'deletedItems':
                        _openDeletedItemsScreen();
                        break;
                      case 'settings':
                        _openSettingsScreen();
                        break;
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'share',
                      child: ListTile(
                        leading: const Icon(Icons.share),
                        title: Text(l10n.shareReport),
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'deletedItems',
                      child: ListTile(
                        leading: const Icon(Icons.restore_from_trash),
                        title: Text(l10n.deletedItems),
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'settings',
                      child: ListTile(
                        leading: const Icon(Icons.settings),
                        title: Text(l10n.settings),
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem<String>(
                      enabled: false,
                      child: StatefulBuilder(
                        builder: (BuildContext context, StateSetter setState) {
                          return ListTile(
                            leading: Icon(
                              themeService.themeMode == ThemeMode.dark
                                  ? Icons.dark_mode
                                  : Icons.light_mode,
                            ),
                            title: Text(l10n.darkMode),
                            trailing: Switch(
                              value: themeService.themeMode == ThemeMode.dark,
                              onChanged: (bool value) {
                                setState(() {
                                  themeService.setTheme(
                                    value ? ThemeMode.dark : ThemeMode.light,
                                  );
                                });
                              },
                            ),
                          );
                        },
                      ),
                    )
                  ],
                ),
              ],
            ),
            body: GestureDetector(
              key: const ValueKey<String>('mainFinanceSwipeArea'),
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: _handleHorizontalTabDrag,
              child: model.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : IndexedStack(
                      index: _selectedDestinationIndex,
                      children: [
                        const CalculatorScreen(),
                        _buildOverviewBody(
                          l10n: l10n,
                          model: model,
                          locale: locale,
                          currencyCode: currencyCode,
                        ),
                        const MonthlyHistoryScreen(embedded: true),
                      ],
                    ),
            ),
            bottomNavigationBar: model.isLoading
                ? null
                : _buildBottomNavigation(
                    l10n: l10n,
                    model: model,
                    locale: locale,
                    currencyCode: currencyCode,
                  ),
          );
        },
      ),
    );
  }
}
