import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/features/finance/services/pdf_service.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

// --- Import Notification Service & Timezone ---
import 'package:financial_calculator/core/services/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/services/theme_service.dart';
import '../../../core/utils/currency_helper.dart';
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
import 'history_screen.dart';
import 'package:financial_calculator/features/settings/screens/settings_screen.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  // --- Lifecycle & Business Logic ---

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await Provider.of<FinanceModel>(context, listen: false).loadAllData();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Error loading data: $e')));
        }
      }
    });
  }

  double _calculateDisposableIncome(FinanceModel model) {
    final totalIncome =
    model.incomes.fold<double>(0, (sum, item) => sum + item.amount);
    final totalExpenses =
    model.expenses.fold<double>(0, (sum, item) => sum + item.amount);
    return totalIncome - totalExpenses;
  }

  // --- Navigation & Action Methods (No changes needed here) ---

  Future<void> _sharePdfReport() async {
    final messenger = ScaffoldMessenger.of(context);
    final model = Provider.of<FinanceModel>(context, listen: false);
    final currentLocale = Localizations.localeOf(context).toString();
    final disposableIncome = _calculateDisposableIncome(model);
    final totalIncome =
    model.incomes.fold<double>(0, (sum, item) => sum + item.amount);
    final totalExpenses =
    model.expenses.fold<double>(0, (sum, item) => sum + item.amount);
    final totalSavings =
    model.savings.fold<double>(0, (sum, item) => sum + item.amount);

    messenger.showSnackBar(const SnackBar(content: Text('Generating PDF report...')));

    if (kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Sharing is not available on this platform.')));
      return;
    }

    final pdfService = PdfService(
      incomes: model.incomes,
      expenses: model.expenses,
      savings: model.savings,
      deletedItems: model.deletedItems,
      totalIncome: totalIncome,
      totalExpenses: totalExpenses,
      totalSavings: totalSavings,
      disposableIncome: disposableIncome,
      locale: currentLocale,
    );

    try {
      final filePath = await pdfService.generatePdf();
      await Share.shareXFiles([XFile(filePath)],
          text: 'Here is my financial summary report.');
    } catch (e) {
      messenger.showSnackBar(
          SnackBar(content: Text('Error generating or sharing PDF: $e')));
    }
  }

  void _openHistoryScreen() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const HistoryScreen()));
  }

  void _openSettingsScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  void _showSummaryDialog() {
    final model = Provider.of<FinanceModel>(context, listen: false);
    final locale = CurrencyHelper.deviceLocale;

    showDialog(
      context: context,
      builder: (_) => SummaryDialog(
        incomes: model.incomes,
        expenses: model.expenses,
        savings: model.savings,
        deletedItems: model.deletedItems,
        locale: locale,
      ),
    );
  }

  // --- Dialog Methods for Adding/Editing Items ---

  void _addItem<T extends FinancialItem>({
    required String title,
    required Function(T) onSave,
  }) {
    final locale = CurrencyHelper.deviceLocale;

    if (T == ExpenseItem) {
      showDialog(
        context: context,
        builder: (_) => AddExpenseDialog(
            title: title, onSave: (item) => onSave(item as T), locale: locale),
      );
    } else if (T == SavingItem) {
      showDialog(
        context: context,
        builder: (_) => AddSavingDialog(
            title: title, onSave: (item) => onSave(item as T), locale: locale),
      );
    } else {
      // --- FIX: Handle TransactionItem with new date logic ---
      showDialog(
        context: context,
        builder: (_) => AddItemDialog(
          title: title,
          onSave: (name, amount, frequency, date) async {
            final item = TransactionItem(
              name: name,
              icon: Icons.attach_money,
              amount: amount,
              frequency: frequency,
              incomeDate: date, // Save the date
            );
            onSave(item as T);

            // --- Notification Logic ---
            const bool postIncomeSummaryEnabled = true;

            if (postIncomeSummaryEnabled &&
                frequency != IncomeFrequency.none) {
              await _scheduleNotificationForItem(item);
            }
          },
          locale: locale,
        ),
      );
    }
  }

  void _editItem<T extends FinancialItem>({
    required String title,
    required T itemToEdit,
    required Function(FinancialItem, FinancialItem) onSave,
  }) {
    final locale = CurrencyHelper.deviceLocale;

    if (itemToEdit is ExpenseItem) {
      showDialog(
        context: context,
        builder: (_) => AddExpenseDialog(
          title: title,
          item: itemToEdit,
          onSave: (newItem) => onSave(itemToEdit, newItem),
          locale: locale,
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
          initialFrequency: itemToEdit.frequency, // Pass frequency for state initialization
          initialDate: itemToEdit.incomeDate,   // Pass date for state initialization
          onSave: (name, amount, frequency, date) {
            final newItem = TransactionItem(
              id: itemToEdit.id,
              name: name,
              icon: itemToEdit.icon,
              amount: amount,
              createdAt: itemToEdit.createdAt,
              frequency: frequency,
              incomeDate: date, // Save the updated date
            );
            onSave(itemToEdit, newItem);
          },
          locale: locale,
        ),
      );
    }
  }

  /// Schedules a notification for a recurring income item.
  Future<void> _scheduleNotificationForItem(TransactionItem item) async {
    // --- FIX: Use the item's specific incomeDate for scheduling ---
    if (item.incomeDate == null) {
      return; // Can't schedule without a date
    }

    // We schedule the notification based on the *first* income date.
    final tz.TZDateTime firstIncomeDate = tz.TZDateTime.from(item.incomeDate!, tz.local);
    tz.TZDateTime scheduledDate;

    // Schedule for 1 day before the next event
    switch (item.frequency) {
      case IncomeFrequency.daily:
      // For daily, schedule for the day before at a set time (e.g., 9 PM)
        scheduledDate = tz.TZDateTime(tz.local, firstIncomeDate.year, firstIncomeDate.month, firstIncomeDate.day - 1, 21);
        break;
      case IncomeFrequency.weekly:
      // Schedule 1 day before the first date
        scheduledDate = firstIncomeDate.subtract(const Duration(days: 1));
        break;
      case IncomeFrequency.monthly:
      // Schedule 1 day before the first date
        scheduledDate = firstIncomeDate.subtract(const Duration(days: 1));
        break;
      case IncomeFrequency.none:
        return; // Do nothing
    }

    // Ensure we don't schedule a notification in the past
    if (scheduledDate.isBefore(DateTime.now())) {
      // Optional: Add logic here to schedule for the *next* cycle if the first one has passed.
      // For now, we'll just skip scheduling if the date is in the past.
      return;
    }

    try {
      final int notificationId = item.id.hashCode;
      await NotificationService()
          .scheduleIncomeReminder(notificationId, item.name, scheduledDate);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Reminder set for '${item.name}'!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to set reminder: $e")),
        );
      }
    }
  }

  // --- Build Method (No changes needed here) ---
  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final locale = CurrencyHelper.deviceLocale;

    return Scaffold(
      appBar: ThemedAppBar(
        title: 'Financial Calculator',
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'share':
                  _sharePdfReport();
                  break;
                case 'history':
                  _openHistoryScreen();
                  break;
                case 'settings':
                  _openSettingsScreen();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'share',
                child: ListTile(
                    leading: Icon(Icons.share), title: Text('Share Report')),
              ),
              const PopupMenuItem<String>(
                value: 'history',
                child: ListTile(
                    leading: Icon(Icons.history), title: Text('Deleted Items')),
              ),
              const PopupMenuItem<String>(
                value: 'settings',
                child: ListTile(
                    leading: Icon(Icons.settings), title: Text('Settings')),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                enabled: false,
                child: StatefulBuilder(
                  builder: (BuildContext context, StateSetter setState) {
                    return ListTile(
                      leading: Icon(themeService.themeMode == ThemeMode.dark
                          ? Icons.dark_mode
                          : Icons.light_mode),
                      title: const Text('Dark Mode'),
                      trailing: Switch(
                        value: themeService.themeMode == ThemeMode.dark,
                        onChanged: (bool value) {
                          setState(() {
                            themeService.setTheme(
                                value ? ThemeMode.dark : ThemeMode.light);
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
      body: Consumer<FinanceModel>(
        builder: (context, model, child) {
          final disposableIncome = _calculateDisposableIncome(model);
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    const SizedBox(height: 10),
                    IncomePanel(
                      incomes: model.incomes,
                      onAdd: () => _addItem<TransactionItem>(
                        title: 'Add Income',
                        onSave: (item) => model.addIncome(item),
                      ),
                      onDelete: (item) => model.deleteIncome(item),
                      onEdit: (item) => _editItem<TransactionItem>(
                        title: 'Edit Income',
                        itemToEdit: item,
                        onSave: model.updateItem,
                      ),
                      locale: locale,
                    ),
                    const SizedBox(height: 16),
                    ExpensePanel(
                      expenses: model.expenses,
                      onAdd: () => _addItem<ExpenseItem>(
                        title: 'Add Expense',
                        onSave: (item) => model.addExpense(item),
                      ),
                      onDelete: (item) => model.deleteExpense(item),
                      onEdit: (item) => _editItem<ExpenseItem>(
                        title: 'Edit Expense',
                        itemToEdit: item,
                        onSave: model.updateItem,
                      ),
                      locale: locale,
                    ),
                    const SizedBox(height: 16),
                    SavingPanel(
                      savings: model.savings,
                      onAdd: () => _addItem<SavingItem>(
                        title: 'Add Saving',
                        onSave: (item) => model.addSaving(item),
                      ),
                      onDelete: (item) => model.deleteSaving(item),
                      onEdit: (item) => _editItem<SavingItem>(
                        title: 'Edit Saving',
                        itemToEdit: item,
                        onSave: model.updateItem,
                      ),
                      locale: locale,
                    ),
                    const SizedBox(height: 80), // Space at the bottom
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
                child: ResultCard(
                  amount: disposableIncome,
                  isPositive: disposableIncome >= 0,
                  locale: locale,
                  onTap: _showSummaryDialog,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
