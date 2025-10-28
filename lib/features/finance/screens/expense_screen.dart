import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/core/widgets/themed_app_bar.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/services/finance_service.dart';
import 'package:financial_calculator/features/finance/widgets/dialogs/add_item_dialog.dart';
import 'package:financial_calculator/features/finance/widgets/panels/expense_panel.dart';
import 'package:financial_calculator/features/finance/widgets/panels/income_panel.dart';
import 'package:financial_calculator/features/finance/widgets/panels/saving_panel.dart';
import 'package:financial_calculator/features/finance/widgets/result_card.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  // Services
  late final FinanceService _financeService;
  late final LocalStorageService _storageService;

  // State Lists
  List<TransactionItem> _incomes = [];
  List<ExpenseItem> _expenses = [];
  List<SavingItem> _savings = [];
  List<DeletedItem> _recentlyDeleted = [];

  // Calculated Totals
  double _totalIncome = 0;
  double _totalExpenses = 0;
  double _totalSavings = 0;
  double _disposableIncome = 0;

  // State Management
  bool _isLoading = true;
  String? _initializationError;

  @override
  void initState() {
    super.initState();
    _financeService = FinanceService();
    _storageService = LocalStorageService();
    _loadAllData();
  }

  /// Loads all financial data from local storage and updates the state.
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

  /// Saves all data at once using the single `saveData` method.
  Future<void> _saveAllData() async {
    await _storageService.saveData(
      incomes: _incomes,
      expenses: _expenses,
      savings: _savings,
      recentlyDeleted: _recentlyDeleted,
    );
  }

  /// Recalculates all financial totals and the final disposable income.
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

  /// --- DIRECT ADD METHODS ---
  /// Opens the AddItemDialog specifically for incomes.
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

  /// Opens the AddItemDialog specifically for expenses.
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

  /// Opens the AddItemDialog specifically for savings.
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

  /// --- NEW EDIT METHODS ---
  /// Opens the dialog to edit an income item.
  Future<void> _editIncomeItem(TransactionItem itemToEdit) async {
    final editedItem = await showDialog<TransactionItem>(
      context: context,
      builder: (context) => AddItemDialog(
        category: Category.income,
        itemToEdit: itemToEdit, // Pass the item to the dialog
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

  // Opens the dialog to edit an expense item.
  Future<void> _editExpenseItem(ExpenseItem itemToEdit) async {
    final editedItem = await showDialog<ExpenseItem>(
      context: context,
      builder: (context) => AddItemDialog(
        category: Category.expense,
        itemToEdit: itemToEdit, // Pass the item to the dialog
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

  // Opens the dialog to edit a saving item.
  Future<void> _editSavingItem(SavingItem itemToEdit) async {
    final editedItem = await showDialog<SavingItem>(
      context: context,
      builder: (context) => AddItemDialog(
        category: Category.saving,
        itemToEdit: itemToEdit, // Pass the item to the dialog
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


  // --- DELETE METHODS ---
  void _deleteIncome(TransactionItem income) {
    setState(() {
      _incomes.removeWhere((item) => item.name == income.name);
      _recentlyDeleted.add(DeletedItem(item: income, category: Category.income));
      _calculateTotals();
    });
    _saveAllData();
    _showUndoSnackBar();
  }

  void _deleteExpense(ExpenseItem expense) {
    setState(() {
      _expenses.removeWhere((item) => item.name == expense.name);
      _recentlyDeleted.add(DeletedItem(item: expense, category: Category.expense));
      _calculateTotals();
    });
    _saveAllData();
    _showUndoSnackBar();
  }

  void _deleteSaving(SavingItem saving) {
    setState(() {
      _savings.removeWhere((item) => item.name == saving.name);
      _recentlyDeleted.add(DeletedItem(item: saving, category: Category.saving));
      _calculateTotals();
    });
    _saveAllData();
    _showUndoSnackBar();
  }

  void _showUndoSnackBar() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Item deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: _restoreLastDeletedItem,
        ),
      ),
    );
  }

  void _restoreLastDeletedItem() {
    if (_recentlyDeleted.isEmpty) return;
    setState(() {
      final lastDeleted = _recentlyDeleted.removeLast();
      if (lastDeleted.item is TransactionItem && lastDeleted.category == Category.income) {
        _incomes.add(lastDeleted.item as TransactionItem);
      } else if (lastDeleted.item is ExpenseItem && lastDeleted.category == Category.expense) {
        _expenses.add(lastDeleted.item as ExpenseItem);
      } else if (lastDeleted.item is SavingItem && lastDeleted.category == Category.saving) {
        _savings.add(lastDeleted.item as SavingItem);
      }
      _calculateTotals();
    });
    _saveAllData();
  }

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final localeForCard = AppLocalizations.of(context)?.locale.languageCode;

    return Scaffold(
      appBar: ThemedAppBar(
        title: 'Financial Calculator',
        actions: [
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
            child: _buildBody(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
            child: ResultCard(
              amount: _disposableIncome,
              isPositive: _disposableIncome >= 0,
              locale: localeForCard,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {

    final locale = AppLocalizations.of(context)?.locale.languageCode;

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
              ElevatedButton(
                onPressed: _loadAllData,
                child: const Text('Retry'),
              )
            ],
          ),
        ),
      );
    }
    return ListView(
      children: [
        IncomePanel(incomes: _incomes, onAdd: _addIncomeItem, onDelete: _deleteIncome, onEdit: _editIncomeItem, locale: locale),
        ExpensePanel(expenses: _expenses, onAdd: _addExpenseItem, onDelete: _deleteExpense, onEdit: _editExpenseItem, locale: locale),
        SavingPanel(savings: _savings, onAdd: _addSavingItem, onDelete: _deleteSaving, onEdit: _editSavingItem, locale: locale),
        const SizedBox(height: 80), // Padding at the bottom for scroll space
      ],
    );
  }
}
