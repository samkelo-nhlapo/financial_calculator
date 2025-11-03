import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/services/pdf_service.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/local_storage_service.dart';
import '../../../core/services/theme_service.dart';
import '../../../core/widgets/themed_app_bar.dart';
import '../models/category.dart';
import '../models/deleted_item.dart';
import '../models/expense_item.dart';
import '../models/saving_item.dart';
import '../models/transaction_item.dart';
import '../services/finance_service.dart';
import '../widgets/dialogs/add_item_dialog.dart';
import '../widgets/dialogs/summary_dialog.dart';
import '../widgets/panels/expense_panel.dart';
import '../widgets/panels/income_panel.dart';
import '../widgets/panels/saving_panel.dart';
import '../widgets/result_card.dart';
import 'history_screen.dart';

/// The main screen of the financial calculator app.
///
/// This screen displays the user's financial overview, including income,
/// expenses, and savings. It allows users to add, edit, and delete financial
/// items, and it calculates and displays the disposable income.
class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  // --- SERVICES ---
  late final FinanceService _financeService;
  late final LocalStorageService _storageService;

  // --- STATE LISTS ---
  List<TransactionItem> _incomes = [];
  List<ExpenseItem> _expenses = [];
  List<SavingItem> _savings = [];
  List<DeletedItem> _recentlyDeleted = [];

  // --- CALCULATED TOTALS ---
  double _totalIncome = 0;
  double _totalExpenses = 0;
  double _totalSavings = 0;
  double _disposableIncome = 0;

  // --- UI STATE ---
  bool _isLoading = true;
  String? _initializationError;

  @override
  void initState() {
    super.initState();
    _financeService = FinanceService();
    _storageService = LocalStorageService();
    _loadAllData();
  }

  // --- DATA MANAGEMENT ---

  /// Loads all financial data from local storage.
  ///
  /// Sets the loading state and handles any potential errors during data retrieval.
  Future<void> _loadAllData() async {
    try {
      final data = await _storageService.loadData();
      if (!mounted) return;
      setState(() {
        _incomes = List<TransactionItem>.from(data['incomes'] ?? []);
        _expenses = List<ExpenseItem>.from(data['expenses'] ?? []);
        _savings = List<SavingItem>.from(data['savings'] ?? []);
        _recentlyDeleted = List<DeletedItem>.from(data['recentlyDeleted'] ?? []);
        _calculateTotals();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializationError = "Failed to load data: ${e.toString()}";
        _isLoading = false;
      });
    }
  }

  /// Saves all current financial data to local storage.
  Future<void> _saveAllData() async {
    await _storageService.saveData(
      incomes: _incomes,
      expenses: _expenses,
      savings: _savings,
      recentlyDeleted: _recentlyDeleted,
    );
  }

  /// Recalculates all financial totals and updates the state.
  void _calculateTotals() {
    _totalIncome = _financeService.calculateTotal(_incomes);
    _totalExpenses = _financeService.calculateTotalMonthlyExpenses(_expenses);
    _totalSavings = _financeService.calculateTotalMonthlySavings(_savings);
    _disposableIncome = _financeService.calculateDisposableIncome(
      totalIncome: _totalIncome,
      totalMonthlyExpenses: _totalExpenses,
      totalMonthlySavings: _totalSavings,
    );
  }

  // --- ADD & EDIT METHODS ---

  /// Shows a dialog to add a new income item.
  Future<void> _addIncomeItem() async {
    final newIncome = await showDialog<TransactionItem>(
      context: context,
      builder: (context) => const AddItemDialog(category: Category.income),
    );
    if (!mounted || newIncome == null) return;
    setState(() {
      _incomes.add(newIncome);
      _calculateTotals();
    });
    _saveAllData();
  }

  /// Shows a dialog to add a new expense item.
  Future<void> _addExpenseItem() async {
    final newExpense = await showDialog<ExpenseItem>(
      context: context,
      builder: (context) => const AddItemDialog(category: Category.expense),
    );
    if (!mounted || newExpense == null) return;
    setState(() {
      _expenses.add(newExpense);
      _calculateTotals();
    });
    _saveAllData();
  }

  /// Shows a dialog to add a new saving item.
  Future<void> _addSavingItem() async {
    final newSaving = await showDialog<SavingItem>(
      context: context,
      builder: (context) => const AddItemDialog(category: Category.saving),
    );
    if (!mounted || newSaving == null) return;
    setState(() {
      _savings.add(newSaving);
      _calculateTotals();
    });
    _saveAllData();
  }

  /// Shows a dialog to edit an existing income item.
  Future<void> _editIncomeItem(TransactionItem itemToEdit) async {
    final editedItem = await showDialog<TransactionItem>(
      context: context,
      builder: (context) => AddItemDialog(
        category: Category.income,
        itemToEdit: itemToEdit,
      ),
    );
    if (!mounted || editedItem == null) return;
    setState(() {
      final index = _incomes.indexWhere((item) => item.name == itemToEdit.name);
      if (index != -1) {
        _incomes[index] = editedItem;
      }
      _calculateTotals();
    });
    _saveAllData();
  }

  /// Shows a dialog to edit an existing expense item.
  Future<void> _editExpenseItem(ExpenseItem itemToEdit) async {
    final editedItem = await showDialog<ExpenseItem>(
      context: context,
      builder: (context) => AddItemDialog(
        category: Category.expense,
        itemToEdit: itemToEdit,
      ),
    );
    if (!mounted || editedItem == null) return;
    setState(() {
      final index = _expenses.indexWhere((item) => item.name == itemToEdit.name);
      if (index != -1) {
        _expenses[index] = editedItem;
      }
      _calculateTotals();
    });
    _saveAllData();
  }

  /// Shows a dialog to edit an existing saving item.
  Future<void> _editSavingItem(SavingItem itemToEdit) async {
    final editedItem = await showDialog<SavingItem>(
      context: context,
      builder: (context) => AddItemDialog(
        category: Category.saving,
        itemToEdit: itemToEdit,
      ),
    );
    if (!mounted || editedItem == null) return;
    setState(() {
      final index = _savings.indexWhere((item) => item.name == itemToEdit.name);
      if (index != -1) {
        _savings[index] = editedItem;
      }
      _calculateTotals();
    });
    _saveAllData();
  }

  // --- DELETE & RESTORE METHODS ---

  /// Deletes an income item and adds it to the recently deleted list.
  void _deleteIncome(TransactionItem income) {
    setState(() {
      _incomes.removeWhere((item) => item.name == income.name);
      _recentlyDeleted.add(DeletedItem(
        item: income,
        category: Category.income,
        createdAt: income.createdAt,
        deletedAt: DateTime.now(),
      ));
      _calculateTotals();
    });
    _saveAllData();
    _showUndoSnackBar();
  }

  /// Deletes an expense item and adds it to the recently deleted list.
  void _deleteExpense(ExpenseItem expense) {
    setState(() {
      _expenses.removeWhere((item) => item.name == expense.name);
      _recentlyDeleted.add(DeletedItem(
        item: expense,
        category: Category.expense,
        createdAt: expense.createdAt,
        deletedAt: DateTime.now(),
      ));
      _calculateTotals();
    });
    _saveAllData();
    _showUndoSnackBar();
  }

  /// Deletes a saving item and adds it to the recently deleted list.
  void _deleteSaving(SavingItem saving) {
    setState(() {
      _savings.removeWhere((item) => item.name == saving.name);
      _recentlyDeleted.add(DeletedItem(
        item: saving,
        category: Category.saving,
        createdAt: saving.createdAt,
        deletedAt: DateTime.now(),
      ));
      _calculateTotals();
    });
    _saveAllData();
    _showUndoSnackBar();
  }

  /// Restores a deleted item from the recently deleted list.
  void _restoreItem(DeletedItem deletedItem) {
    final FinancialItem itemToRestore = deletedItem.item as FinancialItem;
    final bool itemExistsInDeletedList = _recentlyDeleted.any((d) =>
    (d.item as FinancialItem).name == itemToRestore.name &&
        d.category == deletedItem.category);

    if (itemExistsInDeletedList) {
      setState(() {
        if (itemToRestore is TransactionItem && deletedItem.category == Category.income) {
          _incomes.add(itemToRestore);
        } else if (itemToRestore is ExpenseItem && deletedItem.category == Category.expense) {
          _expenses.add(itemToRestore);
        } else if (itemToRestore is SavingItem && deletedItem.category == Category.saving) {
          _savings.add(itemToRestore);
        }
        _recentlyDeleted.removeWhere((d) =>
        (d.item as FinancialItem).name == itemToRestore.name &&
            d.category == deletedItem.category);
        _calculateTotals();
      });
      _saveAllData();
    }
  }

  /// Shows a snackbar with an "UNDO" action after an item is deleted.
  void _showUndoSnackBar() {
    if (!mounted || _recentlyDeleted.isEmpty) return;
    final lastDeleted = _recentlyDeleted.last;
    final FinancialItem item = lastDeleted.item as FinancialItem;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('"${item.name}" deleted'),
      action: SnackBarAction(label: 'UNDO', onPressed: () => _restoreItem(lastDeleted)),
    ));
  }

  // --- NAVIGATION, DIALOGS, & SHARING ---

  /// Shows a dialog with a summary of the financial data.
  void _showSummaryDialog() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return SummaryDialog(
          incomes: _incomes,
          expenses: _expenses,
          savings: _savings,
          totalIncome: _totalIncome,
          totalExpenses: _totalExpenses,
          totalSavings: _totalSavings,
          disposableIncome: _disposableIncome,
          locale: Localizations.localeOf(dialogContext).languageCode,
        );
      },
    );
  }

  /// Navigates to the history screen to show deleted items.
  void _openHistoryScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => HistoryScreen(
          deletedItems: List.from(_recentlyDeleted),
          onRestore: (itemToRestore) {
            _restoreItem(itemToRestore);
            final FinancialItem restoredItem = itemToRestore.item as FinancialItem;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('"${restoredItem.name}" has been restored.')),
            );
          },
        ),
      ),
    ).then((_) {
      setState(() {});
    });
  }

  /// Generates and shares a PDF report of the financial summary.
  Future<void> _sharePdfReport() async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: Text('Generating PDF report...')));

    if (kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Sharing is not available on this platform.')),
      );
      return;
    }

    final pdfService = PdfService(
      incomes: _incomes.cast<FinancialItem>(),
      expenses: _expenses.cast<FinancialItem>(),
      savings: _savings.cast<FinancialItem>(),
      deletedItems: _recentlyDeleted,
      totalIncome: _totalIncome,
      totalExpenses: _totalExpenses,
      totalSavings: _totalSavings,
      disposableIncome: _disposableIncome,
    );

    try {
      final filePath = await pdfService.generatePdf();
      await Share.shareXFiles([XFile(filePath)], text: 'Here is my financial summary report.');
    } catch (e) {
      if(e is UnimplementedError){
        messenger.showSnackBar(
          const SnackBar(content: Text('Sharing is not available on this device.')),
        );
        return;
      }
      messenger.showSnackBar(
        SnackBar(content: Text('Error generating or sharing PDF: $e')),
      );
    }
  }

  // --- BUILD METHOD ---

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: ThemedAppBar(
        title: 'Financial Calculator',
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share Report as PDF',
            onPressed: _sharePdfReport,
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Deleted Items',
            onPressed: _openHistoryScreen,
          ),
          Switch(
            value: themeService.themeMode == ThemeMode.dark,
            onChanged: (value) {
              themeService.setTheme(value ? ThemeMode.dark : ThemeMode.light);
            },
            activeThumbColor: Theme.of(context).colorScheme.primary,
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildBody(locale),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
            child: ResultCard(
              amount: _disposableIncome,
              isPositive: _disposableIncome >= 0,
              locale: locale,
              onTap: _showSummaryDialog,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the main body of the screen.
  ///
  /// Displays a loading indicator, an error message, or the list of financial panels.
  Widget _buildBody(String locale) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_initializationError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _initializationError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _loadAllData, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    return ListView(
      children: [
        IncomePanel(
          incomes: _incomes,
          onAdd: _addIncomeItem,
          onDelete: _deleteIncome,
          onEdit: _editIncomeItem,
          locale: locale,
        ),
        ExpensePanel(
          expenses: _expenses,
          onAdd: _addExpenseItem,
          onDelete: _deleteExpense,
          onEdit: _editExpenseItem,
          locale: locale,
        ),
        SavingPanel(
          savings: _savings,
          onAdd: _addSavingItem,
          onDelete: _deleteSaving,
          onEdit: _editSavingItem,
          locale: locale,
        ),
        const SizedBox(height: 80), // Padding at the bottom for scroll space
      ],
    );
  }
}
