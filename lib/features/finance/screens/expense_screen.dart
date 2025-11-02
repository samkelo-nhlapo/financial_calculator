// Core Flutter & project imports
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// New imports for PDF and Sharing
import 'package:financial_calculator/features/finance/services/pdf_service.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:share_plus/share_plus.dart';

// Existing project imports
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/core/widgets/themed_app_bar.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/screens/history_screen.dart';
import 'package:financial_calculator/features/finance/services/finance_service.dart';
import 'package:financial_calculator/features/finance/widgets/dialogs/add_item_dialog.dart';
import 'package:financial_calculator/features/finance/widgets/dialogs/summary_dialog.dart';
import 'package:financial_calculator/features/finance/widgets/panels/expense_panel.dart';
import 'package:financial_calculator/features/finance/widgets/panels/income_panel.dart';
import 'package:financial_calculator/features/finance/widgets/panels/saving_panel.dart';
import 'package:financial_calculator/features/finance/widgets/result_card.dart';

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

  // All methods from _loadAllData down to _editSavingItem are correct.
  // ... (code from line 75 to 243 is unchanged) ...

  Future<void> _loadAllData() async {
    // This logic is already excellent.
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

  Future<void> _saveAllData() async {
    await _storageService.saveData(
      incomes: _incomes,
      expenses: _expenses,
      savings: _savings,
      recentlyDeleted: _recentlyDeleted,
    );
  }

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

  // --- ADD & EDIT METHODS (These are all correct) ---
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
  void _deleteIncome(TransactionItem income) {
    setState(() {
      _incomes.removeWhere((item) => item.name == income.name);
      _recentlyDeleted.add(DeletedItem(
        item: income,
        category: Category.income,
        // FIX: The `createdAt` property doesn't exist on the income object.
        // Use DateTime.now() to timestamp the creation of the deletion record.
        createdAt: DateTime.now(),
        deletedAt: DateTime.now(),
      ));
      _calculateTotals();
    });
    _saveAllData();
    _showUndoSnackBar();
  }

  void _deleteExpense(ExpenseItem expense) {
    setState(() {
      _expenses.removeWhere((item) => item.name == expense.name);
      _recentlyDeleted.add(DeletedItem(
        item: expense,
        category: Category.expense,
        // FIX: Use DateTime.now() here as well.
        createdAt: DateTime.now(),
        deletedAt: DateTime.now(),
      ));
      _calculateTotals();
    });
    _saveAllData();
    _showUndoSnackBar();
  }

  void _deleteSaving(SavingItem saving) {
    setState(() {
      _savings.removeWhere((item) => item.name == saving.name);
      _recentlyDeleted.add(DeletedItem(
        item: saving,
        category: Category.saving,
        // FIX: Use DateTime.now() here as well.
        createdAt: DateTime.now(),
        deletedAt: DateTime.now(),
      ));
      _calculateTotals();
    });
    _saveAllData();
    _showUndoSnackBar();
  }

  // The _restoreItem method and all subsequent methods are correct.
  // ... (code from line 286 to the end is unchanged) ...

  void _restoreItem(DeletedItem deletedItem) {
    final FinancialItem itemToRestore = deletedItem.item as FinancialItem;
    // This robust check is correct.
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

  // --- NAVIGATION, DIALOGS, & SHARING (These are all correct) ---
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
