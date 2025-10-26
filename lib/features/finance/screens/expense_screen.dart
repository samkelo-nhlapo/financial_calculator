import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/widgets/dialogs/themed_app_bar.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/services/finance_service.dart';
import 'package:financial_calculator/features/finance/widgets/dialogs/add_item_dialog.dart';
import 'package:financial_calculator/features/finance/widgets/dialogs/category_selection_dialog.dart';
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
      setState(() {
        _incomes = List<TransactionItem>.from(data['incomes'] ?? []);
        _expenses = List<ExpenseItem>.from(data['expenses'] ?? []);
        _savings = List<SavingItem>.from(data['savings'] ?? []);
        _calculateTotals();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _initializationError = "Failed to load data: ${e.toString()}";
        _isLoading = false;
      });
    }
  }

  /// **FIX 3: Creates a single method to save all data at once.**
  Future<void> _saveAllData() async {
    // This method now matches the LocalStorageService perfectly.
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

  /// Opens the dialog to select a category, then opens the appropriate "add item" dialog.
  Future<void> _selectAndAddItem() async {
    final Category? selectedCategory = await showDialog<Category>(
      context: context,
      builder: (context) => const CategorySelectionDialog(),
    );

    if (selectedCategory == null) return; // User canceled

    dynamic newItem;
    if (selectedCategory == Category.income) {
      newItem = await showDialog<TransactionItem>(
        context: context,
        builder: (context) => const AddItemDialog(category: Category.income),
      );
      if (newItem != null) _addIncome(newItem);
    } else if (selectedCategory == Category.expense) {
      newItem = await showDialog<ExpenseItem>(
        context: context,
        builder: (context) => const AddItemDialog(category: Category.expense),
      );
      if (newItem != null) _addExpense(newItem);
    } else if (selectedCategory == Category.saving) {
      newItem = await showDialog<SavingItem>(
        context: context,
        builder: (context) => const AddItemDialog(category: Category.saving),
      );
      if (newItem != null) _addSaving(newItem);
    }
  }

  // --- ADD METHODS ---
  void _addIncome(TransactionItem income) {
    setState(() {
      _incomes.add(income);
      _calculateTotals();
    });
    _saveAllData();
  }

  void _addExpense(ExpenseItem expense) {
    setState(() {
      _expenses.add(expense);
      _calculateTotals();
    });
    _saveAllData();
  }

  void _addSaving(SavingItem saving) {
    setState(() {
      _savings.add(saving);
      _calculateTotals();
    });
    _saveAllData();
  }

  // --- DELETE METHODS ---
  void _deleteIncome(TransactionItem income) {
    setState(() {
      _incomes.removeWhere((item) => item.name == income.name); // Simple removal logic
      _calculateTotals();
    });
    _saveAllData();
  }

  void _deleteExpense(ExpenseItem expense) {
    setState(() {
      _expenses.removeWhere((item) => item.name == expense.name);
      _calculateTotals();
    });
    _saveAllData();
  }

  void _deleteSaving(SavingItem saving) {
    setState(() {
      _savings.removeWhere((item) => item.name == saving.name);
      _calculateTotals();
    });
    _saveAllData();
  }

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final locale = AppLocalizations.of(context)?.localeName;

    return Scaffold(
      appBar: ThemedAppBar(
        title: 'Financial Calculator',
        actions: [
          Switch(
            value: themeService.themeMode == ThemeMode.dark,
            onChanged: (value) {
              themeService.setTheme(value ? ThemeMode.dark : ThemeMode.light);
            },
            activeColor: Theme.of(context).colorScheme.primary,
          )
        ],
      ),
      body: _buildBody(locale),
      floatingActionButton: FloatingActionButton(
        onPressed: _selectAndAddItem,
        tooltip: 'Add Item',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Builds the main body of the screen based on the current loading and error state.
  Widget _buildBody(String? locale) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_initializationError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            _initializationError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ResultCard(
                amount: _disposableIncome,
                isPositive: _disposableIncome >= 0,
                locale: locale,
              ),
            ),
            const SizedBox(height: 8),
            IncomePanel(incomes: _incomes, onDelete: _deleteIncome),
            ExpensePanel(expenses: _expenses, onDelete: _deleteExpense),
            SavingPanel(savings: _savings, onDelete: _deleteSaving),
            const SizedBox(height: 80), // Space for the FAB
          ],
        ),
      ),
    );
  }
}
