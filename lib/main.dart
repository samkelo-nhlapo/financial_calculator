import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// --- Data Models (Updated with JSON serialization) ---

/// Enum to identify the category of a transaction.
enum Category { income, expense, saving }

/// Represents a simple financial transaction for income.
class TransactionItem {
  String name;
  double amount;
  IconData icon;
  TransactionItem({required this.name, required this.amount, required this.icon});

  // Serialization
  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      name: json['name'],
      amount: json['amount'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'amount': amount,
      'icon': icon.codePoint,
    };
  }
}

/// Represents a financial expense.
class ExpenseItem {
  String name;
  double totalAmount;
  double monthlyPayment;
  IconData icon;
  bool isPayoff;

  ExpenseItem({
    required this.name,
    required this.monthlyPayment,
    required this.icon,
    this.totalAmount = 0,
    this.isPayoff = false,
  });

  int? get monthsToPayOff {
    if (!isPayoff || monthlyPayment <= 0) return null;
    return (totalAmount / monthlyPayment).ceil();
  }

  // Serialization
  factory ExpenseItem.fromJson(Map<String, dynamic> json) {
    return ExpenseItem(
      name: json['name'],
      monthlyPayment: json['monthlyPayment'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
      totalAmount: json['totalAmount'],
      isPayoff: json['isPayoff'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'monthlyPayment': monthlyPayment,
      'icon': icon.codePoint,
      'totalAmount': totalAmount,
      'isPayoff': isPayoff,
    };
  }
}

/// Enum to define the type of saving plan.
enum SavingType { goalBased, fixedPeriod }

/// Represents a saving plan.
class SavingItem {
  String name;
  double monthlyContribution;
  IconData icon;
  SavingType type;
  double? goalAmount;
  int? periodInMonths;

  SavingItem({
    required this.name,
    required this.monthlyContribution,
    required this.icon,
    required this.type,
    this.goalAmount,
    this.periodInMonths,
  });

  int? get monthsToReachGoal {
    if (type != SavingType.goalBased || monthlyContribution <= 0 || goalAmount == null) return null;
    return (goalAmount! / monthlyContribution).ceil();
  }

  double? get totalSavedAtEnd {
    if (type != SavingType.fixedPeriod || periodInMonths == null) return null;
    return monthlyContribution * periodInMonths!;
  }

  // Serialization
  factory SavingItem.fromJson(Map<String, dynamic> json) {
    return SavingItem(
      name: json['name'],
      monthlyContribution: json['monthlyContribution'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
      type: SavingType.values[json['type']],
      goalAmount: json['goalAmount'],
      periodInMonths: json['periodInMonths'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'monthlyContribution': monthlyContribution,
      'icon': icon.codePoint,
      'type': type.index,
      'goalAmount': goalAmount,
      'periodInMonths': periodInMonths,
    };
  }
}

/// Wraps a deleted item to keep track of its original category.
class DeletedItem {
  final Object item;
  final Category category;
  DeletedItem({required this.item, required this.category});
}

// --- NEW: Local Storage Service ---
class LocalStorageService {
  static const String _incomesKey = 'incomes';
  static const String _expensesKey = 'expenses';
  static const String _savingsKey = 'savings';
  // FIX: Added a key for recently deleted items to persist them
  static const String _recentlyDeletedKey = 'recentlyDeleted';

  Future<void> saveData({
    required List<TransactionItem> incomes,
    required List<ExpenseItem> expenses,
    required List<SavingItem> savings,
    // FIX: Add recentlyDeleted to be saved
    required List<DeletedItem> recentlyDeleted,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final incomesJson = jsonEncode(incomes.map((item) => item.toJson()).toList());
    await prefs.setString(_incomesKey, incomesJson);

    final expensesJson = jsonEncode(expenses.map((item) => item.toJson()).toList());
    await prefs.setString(_expensesKey, expensesJson);

    final savingsJson = jsonEncode(savings.map((item) => item.toJson()).toList());
    await prefs.setString(_savingsKey, savingsJson);

    // FIX: Persist the recently deleted list
    // Note: We need a more robust way to serialize DeletedItem
    final recentlyDeletedJson = jsonEncode(recentlyDeleted.map((deleted) {
      dynamic itemJson;
      if (deleted.item is TransactionItem) {
        itemJson = (deleted.item as TransactionItem).toJson();
      } else if (deleted.item is ExpenseItem) {
        itemJson = (deleted.item as ExpenseItem).toJson();
      } else if (deleted.item is SavingItem) {
        itemJson = (deleted.item as SavingItem).toJson();
      }
      return {'category': deleted.category.index, 'item': itemJson};
    }).toList());
    await prefs.setString(_recentlyDeletedKey, recentlyDeletedJson);
  }

  Future<Map<String, List<dynamic>>> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final incomesJson = prefs.getString(_incomesKey);
    final expensesJson = prefs.getString(_expensesKey);
    final savingsJson = prefs.getString(_savingsKey);
    // FIX: Load the recently deleted list
    final recentlyDeletedJson = prefs.getString(_recentlyDeletedKey);

    final List<TransactionItem> incomes = incomesJson != null
        ? (jsonDecode(incomesJson) as List).map((i) => TransactionItem.fromJson(i)).toList()
        : [];

    final List<ExpenseItem> expenses = expensesJson != null
        ? (jsonDecode(expensesJson) as List).map((i) => ExpenseItem.fromJson(i)).toList()
        : [];

    final List<SavingItem> savings = savingsJson != null
        ? (jsonDecode(savingsJson) as List).map((i) => SavingItem.fromJson(i)).toList()
        : [];

    // FIX: Deserialize the recently deleted list
    final List<DeletedItem> recentlyDeleted = [];
    if (recentlyDeletedJson != null) {
      final List<dynamic> decodedList = jsonDecode(recentlyDeletedJson);
      for (var map in decodedList) {
        Category category = Category.values[map['category']];
        Object item;
        switch (category) {
          case Category.income:
            item = TransactionItem.fromJson(map['item']);
            break;
          case Category.expense:
            item = ExpenseItem.fromJson(map['item']);
            break;
          case Category.saving:
            item = SavingItem.fromJson(map['item']);
            break;
        }
        recentlyDeleted.add(DeletedItem(item: item, category: category));
      }
    }

    return {
      'incomes': incomes,
      'expenses': expenses,
      'savings': savings,
      'recentlyDeleted': recentlyDeleted,
    };
  }
}


void main() {
  runApp(const MyApp());
}

/// The root widget of the financial calculator application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Financial Calculator',
      theme: ThemeData(
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('en', 'ZA'),
        Locale('en', 'US'),
      ],
      home: const ExpenseScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// The main screen of the application.
class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});
  @override
  _ExpenseScreenState createState() => _ExpenseScreenState();
}

/// The state for the [ExpenseScreen].
class _ExpenseScreenState extends State<ExpenseScreen> {
  // --- Data Lists (Now populated from local storage) ---
  List<TransactionItem> _incomes = [];
  List<ExpenseItem> _expenses = [];
  List<SavingItem> _savings = [];

  final LocalStorageService _storageService = LocalStorageService();

  // FIX: This list is also now loaded from persistence
  List<DeletedItem> _recentlyDeleted = [];

  bool _isIncomeExpanded = true;
  bool _isExpensesExpanded = true;
  bool _isSavingsExpanded = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // --- Persistence Methods ---
  Future<void> _loadData() async {
    final data = await _storageService.loadData();
    setState(() {
      _incomes = data['incomes'] as List<TransactionItem>;
      _expenses = data['expenses'] as List<ExpenseItem>;
      _savings = data['savings'] as List<SavingItem>;
      // FIX: Load recently deleted items as well
      _recentlyDeleted = data['recentlyDeleted'] as List<DeletedItem>;
      _isLoading = false;
    });
  }

  Future<void> _saveData() async {
    await _storageService.saveData(
      incomes: _incomes,
      expenses: _expenses,
      savings: _savings,
      // FIX: Pass recently deleted list to be saved
      recentlyDeleted: _recentlyDeleted,
    );
  }

  String _formatCurrency(double amount, String? locale) {
    final formatLocale = locale ?? 'en_ZA';
    return NumberFormat.simpleCurrency(locale: formatLocale).format(amount);
  }

  // --- Core Logic ---
  void _deleteItem(int index, Category category) {
    Object itemToDelete;
    switch (category) {
      case Category.income:
        itemToDelete = _incomes.removeAt(index);
        break;
      case Category.expense:
        itemToDelete = _expenses.removeAt(index);
        break;
      case Category.saving:
        itemToDelete = _savings.removeAt(index);
        break;
    }

    final deletedItem = DeletedItem(item: itemToDelete, category: category);
    setState(() {
      _recentlyDeleted.add(deletedItem);
      _saveData(); // Save state after deletion
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Item deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => _undoDelete(),
        ),
      ),
    );
  }

  void _undoDelete() {
    if (_recentlyDeleted.isEmpty) return;

    final lastDeleted = _recentlyDeleted.removeLast();
    _restoreItem(lastDeleted);
    setState(() {
      _saveData(); // Save state after undo
    });
  }

  void _restoreItem(DeletedItem deletedItem) {
    switch (deletedItem.category) {
      case Category.income:
        _incomes.add(deletedItem.item as TransactionItem);
        break;
      case Category.expense:
        _expenses.add(deletedItem.item as ExpenseItem);
        break;
      case Category.saving:
        _savings.add(deletedItem.item as SavingItem);
        break;
    }
  }

  // FIX: New method to handle permanent deletion
  void _deleteItemPermanently(DeletedItem itemToDelete) {
    setState(() {
      _recentlyDeleted.removeWhere((element) => element.item == itemToDelete.item);
      _saveData(); // Save the updated recently deleted list
    });
  }

  void _navigateToHistory() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoryScreen(
          deletedItems: _recentlyDeleted,
          onUndo: (item) {
            _restoreItem(item);
            _recentlyDeleted.remove(item);
            _saveData(); // Save state after restoring from history
            setState(() {}); // Re-render the main screen
          },
          // FIX: Pass the new callback
          onDeletePermanently: (item) {
            _deleteItemPermanently(item);
          },
        ),
      ),
    );
    // Refresh the main screen's state when returning from history
    setState(() {});
  }

  void _shareSummary() {
    final String? locale = Localizations.localeOf(context).toString();

    double totalIncome = _incomes.fold(0, (sum, item) => sum + item.amount);
    double totalExpenses = _expenses.fold(0, (sum, item) => sum + item.monthlyPayment);
    double totalSavings = _savings.fold(0, (sum, item) => sum + item.monthlyContribution);
    double amountLeft = totalIncome - totalExpenses - totalSavings;

    final summaryString = """
**My Monthly Financial Summary**

**INCOME: ${_formatCurrency(totalIncome, locale)}**
${_incomes.map((i) => "- ${i.name}: ${_formatCurrency(i.amount, locale)}").join('\n')}

**EXPENSES: ${_formatCurrency(totalExpenses, locale)}**
${_expenses.map((e) => "- ${e.name}: ${_formatCurrency(e.monthlyPayment, locale)}").join('\n')}

**SAVINGS: ${_formatCurrency(totalSavings, locale)}**
${_savings.map((s) => "- ${s.name}: ${_formatCurrency(s.monthlyContribution, locale)}").join('\n')}

--------------------
**DISPOSABLE INCOME: ${_formatCurrency(amountLeft, locale)}**
""";

    Share.share(summaryString);
  }

  // --- DIALOG AND EDITING LOGIC (Updated to call _saveData) ---
  void _showTransactionDialog({TransactionItem? item, required Function(String name, double amount) onSave}) {
    final nameController = TextEditingController(text: item?.name);
    final amountController = TextEditingController(text: item?.amount.toString() ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(item == null ? 'Add Income' : 'Edit Income'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) => (value?.isEmpty ?? true) ? 'Please enter a name' : null,
                ),
                TextFormField(
                  controller: amountController,
                  decoration: const InputDecoration(labelText: 'Amount'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter an amount';
                    if (double.tryParse(value) == null) return 'Please enter a valid number';
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  onSave(nameController.text, double.parse(amountController.text));
                  _saveData(); // Save state after adding/editing
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showExpenseDialog({ExpenseItem? item, required Function(String name, double totalAmount, double monthlyPayment, bool isPayoff) onSave,}) {
    final nameController = TextEditingController(text: item?.name);
    final totalAmountController = TextEditingController(text: item?.totalAmount.toString() ?? '');
    final monthlyPaymentController = TextEditingController(text: item?.monthlyPayment.toString() ?? '');
    final formKey = GlobalKey<FormState>();
    bool isPayoff = item?.isPayoff ?? false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateInDialog) {
            return AlertDialog(
              title: Text(item == null ? 'Add Expense' : 'Edit Expense'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(labelText: 'Name'),
                        validator: (value) => (value?.isEmpty ?? true) ? 'Please enter a name' : null,
                      ),
                      SwitchListTile(
                        title: const Text('Payoff Expense?'),
                        value: isPayoff,
                        onChanged: (bool value) => setStateInDialog(() => isPayoff = value),
                      ),
                      if (isPayoff)
                        TextFormField(
                          controller: totalAmountController,
                          decoration: const InputDecoration(labelText: 'Total Amount'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (isPayoff && (double.tryParse(value ?? '') == null)) {
                              return 'Enter a valid total';
                            }
                            return null;
                          },
                        ),
                      TextFormField(
                        controller: monthlyPaymentController,
                        decoration: InputDecoration(labelText: isPayoff ? 'Monthly Payment' : 'Monthly Cost'),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (value) => (double.tryParse(value ?? '') == null) ? 'Enter a valid number' : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      onSave(
                        nameController.text,
                        double.tryParse(totalAmountController.text) ?? 0,
                        double.parse(monthlyPaymentController.text),
                        isPayoff,
                      );
                      _saveData(); // Save state after adding/editing
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSavingDialog({SavingItem? item, required Function(String name, double monthlyContribution, SavingType type, double? goalAmount, int? periodInMonths) onSave,}) {
    final nameController = TextEditingController(text: item?.name);
    final monthlyContributionController = TextEditingController(text: item?.monthlyContribution.toString() ?? '');
    final goalAmountController = TextEditingController(text: item?.goalAmount?.toString() ?? '');
    final periodController = TextEditingController(text: item?.periodInMonths?.toString() ?? '');
    final formKey = GlobalKey<FormState>();
    SavingType type = item?.type ?? SavingType.goalBased;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateInDialog) {
            return AlertDialog(
              title: Text(item == null ? 'Add Saving Plan' : 'Edit Saving Plan'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(labelText: 'Plan Name'),
                        validator: (value) => (value?.isEmpty ?? true) ? 'Please enter a name' : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text('Saving Type', style: Theme.of(context).textTheme.titleSmall),
                      ),
                      SegmentedButton<SavingType>(
                        segments: const [
                          ButtonSegment(value: SavingType.goalBased, label: Text('Goal')),
                          ButtonSegment(value: SavingType.fixedPeriod, label: Text('Period')),
                        ],
                        selected: {type},
                        onSelectionChanged: (Set<SavingType> newSelection) {
                          setStateInDialog(() => type = newSelection.first);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: monthlyContributionController,
                        decoration: const InputDecoration(labelText: 'Monthly Contribution'),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (value) => (double.tryParse(value ?? '') == null) ? 'Enter a valid contribution' : null,
                      ),
                      if (type == SavingType.goalBased)
                        TextFormField(
                          controller: goalAmountController,
                          decoration: const InputDecoration(labelText: 'Saving Goal Amount'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (value) => (type == SavingType.goalBased && double.tryParse(value ?? '') == null) ? 'Enter a valid goal' : null,
                        )
                      else // type == SavingType.fixedPeriod
                        TextFormField(
                          controller: periodController,
                          decoration: const InputDecoration(labelText: 'Period (in months)'),
                          keyboardType: TextInputType.number,
                          validator: (value) => (type == SavingType.fixedPeriod && int.tryParse(value ?? '') == null) ? 'Enter a valid number of months' : null,
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      onSave(
                        nameController.text,
                        double.parse(monthlyContributionController.text),
                        type,
                        double.tryParse(goalAmountController.text),
                        int.tryParse(periodController.text),
                      );
                      _saveData(); // Save state after adding/editing
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final String? locale = Localizations.localeOf(context).toString();

    double totalIncome = _incomes.fold(0, (sum, item) => sum + item.amount);
    double totalExpenses = _expenses.fold(0, (sum, item) => sum + item.monthlyPayment);
    double totalSavings = _savings.fold(0, (sum, item) => sum + item.monthlyContribution);
    double amountLeft = totalIncome - totalExpenses - totalSavings;
    final bool isPositive = amountLeft >= 0;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.grey[50],
        elevation: 0,
        title: const Text('Financial Summary', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareSummary,
            tooltip: 'Share Summary',
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _navigateToHistory,
            tooltip: 'Deletion History',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: ExpansionPanelList(
                  elevation: 1,
                  expandedHeaderPadding: EdgeInsets.zero,
                  expansionCallback: (int index, bool isExpanded) {
                    setState(() {
                      if (index == 0) _isIncomeExpanded = !_isIncomeExpanded;
                      if (index == 1) _isExpensesExpanded = !_isExpensesExpanded;
                      if (index == 2) _isSavingsExpanded = !_isSavingsExpanded;
                    });
                  },
                  children: [
                    _buildIncomePanel(context, locale, totalIncome),
                    _buildExpensesPanel(context, locale, totalExpenses),
                    _buildSavingsPanel(context, locale, totalSavings),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: _buildResultCard(amountLeft, isPositive, locale),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // --- PANEL BUILDER WIDGETS ---

  ExpansionPanel _buildIncomePanel(BuildContext context, String? locale, double total) {
    return ExpansionPanel(
      isExpanded: _isIncomeExpanded,
      headerBuilder: (BuildContext context, bool isExpanded) {
        return _buildPanelHeader(
          title: 'Income',
          total: total,
          locale: locale,
          icon: Icons.account_balance_wallet_outlined,
          color: Colors.blue,
          onAdd: () => _showTransactionDialog(
              onSave: (name, amount) => setState(() {
                _incomes.add(TransactionItem(name: name, amount: amount, icon: Icons.add_card));
              })),
        );
      },
      body: _buildSimplePanelBody(
        items: _incomes,
        locale: locale,
        onEdit: (index) => _showTransactionDialog(
          item: _incomes[index],
          onSave: (name, amount) => setState(() {
            _incomes[index].name = name;
            _incomes[index].amount = amount;
          }),
        ),
        onDelete: (index) => _deleteItem(index, Category.income),
      ),
    );
  }

  ExpansionPanel _buildExpensesPanel(BuildContext context, String? locale, double total) {
    return ExpansionPanel(
      isExpanded: _isExpensesExpanded,
      headerBuilder: (BuildContext context, bool isExpanded) {
        return _buildPanelHeader(
          title: 'Expenses',
          total: total,
          locale: locale,
          icon: Icons.receipt_long_outlined,
          color: Colors.orange,
          onAdd: () => _showExpenseDialog(
              onSave: (name, totalAmount, monthlyPayment, isPayoff) => setState(() => _expenses.add(ExpenseItem(
                name: name,
                totalAmount: totalAmount,
                monthlyPayment: monthlyPayment,
                isPayoff: isPayoff,
                icon: Icons.receipt_outlined,
              )))),
        );
      },
      body: _buildExpensePanelBody(
        items: _expenses,
        locale: locale,
        onEdit: (index) => _showExpenseDialog(
          item: _expenses[index],
          onSave: (name, totalAmount, monthlyPayment, isPayoff) => setState(() {
            _expenses[index].name = name;
            _expenses[index].totalAmount = totalAmount;
            _expenses[index].monthlyPayment = monthlyPayment;
            _expenses[index].isPayoff = isPayoff;
          }),
        ),
        onDelete: (index) => _deleteItem(index, Category.expense),
      ),
    );
  }

  ExpansionPanel _buildSavingsPanel(BuildContext context, String? locale, double total) {
    return ExpansionPanel(
      isExpanded: _isSavingsExpanded,
      headerBuilder: (BuildContext context, bool isExpanded) {
        return _buildPanelHeader(
          title: 'Savings',
          total: total,
          locale: locale,
          icon: Icons.savings_outlined,
          color: Colors.purple,
          onAdd: () => _showSavingDialog(
              onSave: (name, monthlyContribution, type, goalAmount, periodInMonths) => setState(() => _savings.add(SavingItem(
                name: name,
                monthlyContribution: monthlyContribution,
                type: type,
                goalAmount: goalAmount,
                periodInMonths: periodInMonths,
                icon: Icons.savings,
              )))),
        );
      },
      body: _buildSavingPanelBody(
        items: _savings,
        locale: locale,
        onEdit: (index) => _showSavingDialog(
          item: _savings[index],
          onSave: (name, monthlyContribution, type, goalAmount, periodInMonths) => setState(() {
            _savings[index].name = name;
            _savings[index].monthlyContribution = monthlyContribution;
            _savings[index].type = type;
            _savings[index].goalAmount = goalAmount;
            _savings[index].periodInMonths = periodInMonths;
          }),
        ),
        onDelete: (index) => _deleteItem(index, Category.saving),
      ),
    );
  }


  // --- UI HELPER WIDGETS for Panels ---

  Widget _buildPanelHeader({required String title, required double total, required String? locale, required IconData icon, required Color color, required VoidCallback onAdd,}) {
    return ListTile(
      leading: Icon(icon, size: 28, color: color),
      title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_formatCurrency(total, locale), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          IconButton(
            icon: Icon(Icons.add_circle_outline, color: color, size: 28),
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }

  Widget _buildSimplePanelBody({required List<TransactionItem> items, required String? locale, required Function(int) onEdit, required Function(int) onDelete}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0).copyWith(bottom: 16.0),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          return ListTile(
            dense: true,
            onTap: () => onEdit(index),
            leading: Icon(item.icon, size: 20, color: Colors.grey.shade600),
            title: Text(item.name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_formatCurrency(item.amount, locale), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22), onPressed: () => onDelete(index),),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildExpensePanelBody({required List<ExpenseItem> items, required String? locale, required Function(int) onEdit, required Function(int) onDelete}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0).copyWith(bottom: 16.0),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final months = item.monthsToPayOff;
          bool showPayoffDetails = item.isPayoff && months != null && months > 1;

          return ListTile(
            dense: true,
            onTap: () => onEdit(index),
            leading: Icon(item.icon, size: 20, color: Colors.grey.shade600),
            title: Text(item.name),
            subtitle: showPayoffDetails
                ? Text('Total: ${_formatCurrency(item.totalAmount, locale)} ・ $months months to pay off', style: TextStyle(fontSize: 12, color: Colors.grey.shade500))
                : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_formatCurrency(item.monthlyPayment, locale), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22), onPressed: () => onDelete(index),),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSavingPanelBody({required List<SavingItem> items, required String? locale, required Function(int) onEdit, required Function(int) onDelete}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0).copyWith(bottom: 16.0),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          Widget? subtitle;

          if (item.type == SavingType.goalBased && item.monthsToReachGoal != null) {
            subtitle = Text('Goal: ${_formatCurrency(item.goalAmount!, locale)} ・ ${item.monthsToReachGoal} months to goal', style: TextStyle(fontSize: 12, color: Colors.grey.shade500));
          } else if (item.type == SavingType.fixedPeriod && item.totalSavedAtEnd != null) {
            subtitle = Text('${item.periodInMonths} month period ・ Ends at: ${_formatCurrency(item.totalSavedAtEnd!, locale)}', style: TextStyle(fontSize: 12, color: Colors.grey.shade500));
          }

          return ListTile(
            dense: true,
            onTap: () => onEdit(index),
            leading: Icon(item.icon, size: 20, color: Colors.grey.shade600),
            title: Text(item.name),
            subtitle: subtitle,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_formatCurrency(item.monthlyContribution, locale), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22), onPressed: () => onDelete(index),),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildResultCard(double amount, bool isPositive, String? locale) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: isPositive ? [Colors.green.shade300, Colors.green.shade500] : [Colors.red.shade300, Colors.red.shade500], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Disposable Income', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(_formatCurrency(amount, locale), style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}


// --- History Screen Widget ---
class HistoryScreen extends StatefulWidget {
  final List<DeletedItem> deletedItems;
  final Function(DeletedItem) onUndo;
  // FIX: Add the new callback for permanent deletion
  final Function(DeletedItem) onDeletePermanently;

  const HistoryScreen({
    super.key,
    required this.deletedItems,
    required this.onUndo,
    required this.onDeletePermanently, // FIX: Require the new callback
  });

  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _getItemName(Object item) {
    if (item is TransactionItem) return item.name;
    if (item is ExpenseItem) return item.name;
    if (item is SavingItem) return item.name;
    return 'Unknown Item';
  }

  IconData _getCategoryIcon(Category category) {
    switch (category) {
      case Category.income: return Icons.account_balance_wallet_outlined;
      case Category.expense: return Icons.receipt_long_outlined;
      case Category.saving: return Icons.savings_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Deletion History'),
        backgroundColor: Colors.grey[50],
        elevation: 0,
      ),
      body: widget.deletedItems.isEmpty
          ? const Center(child: Text('No recently deleted items.'))
          : ListView.builder(
        itemCount: widget.deletedItems.length,
        itemBuilder: (context, index) {
          final deletedItem = widget.deletedItems[index];
          return ListTile(
            leading: Icon(_getCategoryIcon(deletedItem.category)),
            title: Text(_getItemName(deletedItem.item)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.undo, color: Colors.blue),
                  tooltip: 'Restore Item',
                  onPressed: () {
                    widget.onUndo(deletedItem);
                    // The UI will update when the previous screen rebuilds state
                    // No need for setState here if Navigator.pop rebuilds the caller
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                  tooltip: 'Delete Permanently',
                  onPressed: () {
                    // FIX: Use the new callback to handle proper deletion
                    widget.onDeletePermanently(deletedItem);
                    // The main screen handles the state update, so we just
                    // need to reflect the change on this screen.
                    setState(() {
                      widget.deletedItems.removeAt(index);
                    });
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
