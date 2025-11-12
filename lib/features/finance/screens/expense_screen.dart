import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/services/pdf_service.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/theme_service.dart';
import '../../../core/widgets/themed_app_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../models/expense_item.dart';
import '../models/saving_item.dart';
import '../models/transaction_item.dart';
import '../widgets/dialogs/add_item_dialog.dart';
import '../widgets/dialogs/summary_dialog.dart';
import '../widgets/panels/expense_panel.dart';
import '../widgets/panels/income_panel.dart';
import '../widgets/panels/saving_panel.dart';
import '../widgets/result_card.dart';
import 'history_screen.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  double _calculateDisposableIncome(FinanceModel model) {
    final totalIncome = model.incomes.fold<double>(0, (sum, item) => sum + item.amount);
    final totalExpenses = model.expenses.fold<double>(0, (sum, item) => sum + item.amount);
    return totalIncome - totalExpenses;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await Provider.of<FinanceModel>(context, listen: false).loadAllData();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading data: $e')));
        }
      }
    });
  }

  Future<void> _sharePdfReport() async {
    final messenger = ScaffoldMessenger.of(context);
    final model = Provider.of<FinanceModel>(context, listen: false);
    final disposableIncome = _calculateDisposableIncome(model);
    final totalIncome = model.incomes.fold<double>(0, (sum, item) => sum + item.amount);
    final totalExpenses = model.expenses.fold<double>(0, (sum, item) => sum + item.amount);
    final totalSavings = model.savings.fold<double>(0, (sum, item) => sum + item.amount);

    messenger.showSnackBar(const SnackBar(content: Text('Generating PDF report...')));

    if (kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Sharing is not available on this platform.')),
      );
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
    );
    try {
      final filePath = await pdfService.generatePdf();
      await Share.shareXFiles([XFile(filePath)], text: 'Here is my financial summary report.');
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error generating or sharing PDF: $e')));
    }
  }

  void _openHistoryScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const HistoryScreen(),
      ),
    );
  }

  void _showSummaryDialog() {
    final model = Provider.of<FinanceModel>(context, listen: false);
    showDialog(
      context: context,
      builder: (_) => SummaryDialog(
        incomes: model.incomes,
        expenses: model.expenses,
        savings: model.savings,
        deletedItems: model.deletedItems,
        locale: AppLocalizations.of(context)!.localeName,
      ),
    );
  }

  void _addItem<T extends FinancialItem>({
    required String title,
    required Function(T) onSave,
  }) {
    showDialog(
      context: context,
      builder: (_) => AddItemDialog(
        title: title,
        onSave: (name, amount) {
          late T newItem;
          if (T == ExpenseItem) {
            newItem = ExpenseItem(
              name: name,
              icon: Icons.receipt_long,
              monthlyPayment: amount,
            ) as T;
          } else if (T == SavingItem) {
            newItem = SavingItem(
              name: name,
              icon: Icons.savings,
              monthlyContribution: amount,
            ) as T;
          } else {
            newItem = TransactionItem(
              name: name,
              icon: Icons.attach_money,
              amount: amount,
            ) as T;
          }
          onSave(newItem);
        },
      ),
    );
  }

  // --- STEP 3: ADD THE _editItem HELPER METHOD ---
  /// Opens the AddItemDialog to edit an existing item.
  void _editItem<T extends FinancialItem>({
    required String title,
    required T itemToEdit, // The item being edited
    required Function(FinancialItem, FinancialItem) onSave,
  }) {
    showDialog(
      context: context,
      builder: (_) => AddItemDialog(
        title: title,
        // Pre-fill the dialog with the existing item's data
        initialName: itemToEdit.name,
        initialAmount: itemToEdit.amount,
        onSave: (name, amount) {
          late T newItem;
          // Create the updated item, preserving the original icon and creation date
          if (T == ExpenseItem) {
            newItem = ExpenseItem(
              id: itemToEdit.id,
              name: name,
              icon: itemToEdit.icon,
              monthlyPayment: amount,
              createdAt: itemToEdit.createdAt,
            ) as T;
          } else if (T == SavingItem) {
            newItem = SavingItem(
              id: itemToEdit.id,
              name: name,
              icon: itemToEdit.icon,
              monthlyContribution: amount,
              createdAt: itemToEdit.createdAt,
            ) as T;
          } else { // TransactionItem
            newItem = TransactionItem(
              id: itemToEdit.id,
              name: name,
              icon: itemToEdit.icon,
              amount: amount,
              createdAt: itemToEdit.createdAt,
            ) as T;
          }
          // The onSave callback now passes BOTH the old and new item to the model
          onSave(itemToEdit, newItem);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final locale = AppLocalizations.of(context)!.localeName;

    return Scaffold(
      appBar: ThemedAppBar(
        title: 'Financial Calculator',
        actions: [
          IconButton(icon: const Icon(Icons.share), tooltip: 'Share Report as PDF', onPressed: _sharePdfReport),
          IconButton(icon: const Icon(Icons.history), tooltip: 'Deleted Items', onPressed: _openHistoryScreen),
          Switch(
            value: themeService.themeMode == ThemeMode.dark,
            onChanged: (value) => themeService.setTheme(value ? ThemeMode.dark : ThemeMode.light),
            activeThumbColor: Theme.of(context).colorScheme.primary,
          )
        ],
      ),
      body: Consumer<FinanceModel>(
        builder: (context, model, child) {
          final disposableIncome = _calculateDisposableIncome(model);
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    IncomePanel(
                      incomes: model.incomes,
                      onAdd: () => _addItem<TransactionItem>(
                        title: 'Add Income',
                        onSave: (item) => model.addIncome(item),
                      ),
                      onDelete: (item) => model.deleteIncome(item),
                      // --- STEP 4: WIRE UP onEdit FOR IncomePanel ---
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
                      // --- STEP 4: WIRE UP onEdit FOR ExpensePanel ---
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
                      // --- STEP 4: WIRE UP onEdit FOR SavingPanel ---
                      onEdit: (item) => _editItem<SavingItem>(
                        title: 'Edit Saving',
                        itemToEdit: item,
                        onSave: model.updateItem,
                      ),
                      locale: locale,
                    ),
                    const SizedBox(height: 80),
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
