import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:logging/logging.dart'; // FIX: Import for logging

// --- FIX: Setup for Production-Ready Features ---

// 1. Logging Setup
final _log = Logger('FinancialApp');

void _setupLogging() {
  Logger.root.level = Level.ALL; // Set the minimum level of logs to be recorded
  Logger.root.onRecord.listen((record) {
    // In a real app, you might send this to a remote logging service
    // For now, we just print to the console
    debugPrint('${record.level.name}: ${record.time}: ${record.message}');
    if (record.error != null) {
      debugPrint('Error: ${record.error}');
    }
    if (record.stackTrace != null) {
      debugPrint('StackTrace: ${record.stackTrace}');
    }
  });
}

// 2. Internationalization (I18n) Setup
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  // This map will hold all the strings for the app.
  // In a real app, you'd have one map per language.
  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'financialSummary': 'Financial Summary',
      'disposableIncome': 'Disposable Income',
      'income': 'Income',
      'expenses': 'Expenses',
      'savings': 'Savings',
      'addIncome': 'Add Income',
      'editIncome': 'Edit Income',
      'addExpense': 'Add Expense',
      'editExpense': 'Edit Expense',
      'addSavingPlan': 'Add Saving Plan',
      'editSavingPlan': 'Edit Saving Plan',
      'name': 'Name',
      'amount': 'Amount',
      'totalAmount': 'Total Amount',
      'monthlyCost': 'Monthly Cost',
      'monthlyPayment': 'Monthly Payment',
      'monthlyContribution': 'Monthly Contribution',
      'savingGoalAmount': 'Saving Goal Amount',
      'periodInMonths': 'Period (in months)',
      'payoffExpense': 'Payoff Expense?',
      'savingType': 'Saving Type',
      'goal': 'Goal',
      'period': 'Period',
      'cancel': 'Cancel',
      'save': 'Save',
      'retry': 'Retry',
      'undo': 'UNDO',
      'itemDeleted': 'Item deleted',
      'deletionHistory': 'Deletion History',
      'noDeletedItems': 'No recently deleted items.',
      'restoreItem': 'Restore Item',
      'deletePermanently': 'Delete Permanently',
      'shareSummary': 'Share Summary',
      'toggleTheme': 'Toggle Theme',
      'dataBackupWarning': 'Data is stored locally on this device.',
      'failedToLoadData': 'Failed to load your data. Please try again.',
      'couldNotSaveData': 'Could not save data. Changes may be lost.',
      // Validation Messages
      'errorEnterName': 'Please enter a name',
      'errorEnterAmount': 'Please enter an amount',
      'errorEnterContribution': 'Enter a contribution',
      'errorEnterTotal': 'Enter a total',
      'errorEnterGoal': 'Enter a valid goal',
      'errorEnterPeriod': 'Enter a valid period',
      'errorInvalidNumber': 'Please enter a valid number',
      'errorAmountPositive': 'Amount must be positive',
      'errorContributionPositive': 'Contribution must be positive',
      'errorGoalPositive': 'Goal must be positive',
      'errorPeriodPositive': 'Period must be positive',
    },
  };

  String _getString(String key) {
    return _localizedValues[locale.languageCode]![key] ?? key;
  }

  // --- Getters for all app strings ---
  String get financialSummary => _getString('financialSummary');
  String get disposableIncome => _getString('disposableIncome');
  String get income => _getString('income');
  String get expenses => _getString('expenses');
  String get savings => _getString('savings');
  String get addIncome => _getString('addIncome');
  String get editIncome => _getString('editIncome');
  String get addExpense => _getString('addExpense');
  String get editExpense => _getString('editExpense');
  String get addSavingPlan => _getString('addSavingPlan');
  String get editSavingPlan => _getString('editSavingPlan');
  String get name => _getString('name');
  String get amount => _getString('amount');
  String get totalAmount => _getString('totalAmount');
  String get monthlyCost => _getString('monthlyCost');
  String get monthlyPayment => _getString('monthlyPayment');
  String get monthlyContribution => _getString('monthlyContribution');
  String get savingGoalAmount => _getString('savingGoalAmount');
  String get periodInMonths => _getString('periodInMonths');
  String get payoffExpense => _getString('payoffExpense');
  String get savingType => _getString('savingType');
  String get goal => _getString('goal');
  String get period => _getString('period');
  String get cancel => _getString('cancel');
  String get save => _getString('save');
  String get retry => _getString('retry');
  String get undo => _getString('undo');
  String get itemDeleted => _getString('itemDeleted');
  String get deletionHistory => _getString('deletionHistory');
  String get noDeletedItems => _getString('noDeletedItems');
  String get restoreItem => _getString('restoreItem');
  String get deletePermanently => _getString('deletePermanently');
  String get shareSummary => _getString('shareSummary');
  String get toggleTheme => _getString('toggleTheme');
  String get dataBackupWarning => _getString('dataBackupWarning');
  String get failedToLoadData => _getString('failedToLoadData');
  String get couldNotSaveData => _getString('couldNotSaveData');
  String get errorEnterName => _getString('errorEnterName');
  String get errorEnterAmount => _getString('errorEnterAmount');
  String get errorEnterContribution => _getString('errorEnterContribution');
  String get errorEnterTotal => _getString('errorEnterTotal');
  String get errorEnterGoal => _getString('errorEnterGoal');
  String get errorEnterPeriod => _getString('errorEnterPeriod');
  String get errorInvalidNumber => _getString('errorInvalidNumber');
  String get errorAmountPositive => _getString('errorAmountPositive');
  String get errorContributionPositive => _getString('errorContributionPositive');
  String get errorGoalPositive => _getString('errorGoalPositive');
  String get errorPeriodPositive => _getString('errorPeriodPositive');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

// --- Data Models ---
enum Category { income, expense, saving }

class TransactionItem {
  String name;
  double amount;
  IconData icon;
  TransactionItem({required this.name, required this.amount, required this.icon});

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      name: json['name'],
      amount: json['amount'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'amount': amount, 'icon': icon.codePoint};
  }
}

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

enum SavingType { goalBased, fixedPeriod }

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

class DeletedItem {
  final Object item;
  final Category category;
  DeletedItem({required this.item, required this.category});
}

// --- Services ---

class LocalStorageService {
  static const String _incomesKey = 'incomes';
  static const String _expensesKey = 'expenses';
  static const String _savingsKey = 'savings';
  static const String _recentlyDeletedKey = 'recentlyDeleted';

  Future<void> saveData({
    required List<TransactionItem> incomes,
    required List<ExpenseItem> expenses,
    required List<SavingItem> savings,
    required List<DeletedItem> recentlyDeleted,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_incomesKey, jsonEncode(incomes.map((item) => item.toJson()).toList()));
    await prefs.setString(_expensesKey, jsonEncode(expenses.map((item) => item.toJson()).toList()));
    await prefs.setString(_savingsKey, jsonEncode(savings.map((item) => item.toJson()).toList()));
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
    final recentlyDeletedJson = prefs.getString(_recentlyDeletedKey);
    final List<TransactionItem> incomes = incomesJson != null ? (jsonDecode(incomesJson) as List).map((i) => TransactionItem.fromJson(i)).toList() : [];
    final List<ExpenseItem> expenses = expensesJson != null ? (jsonDecode(expensesJson) as List).map((i) => ExpenseItem.fromJson(i)).toList() : [];
    final List<SavingItem> savings = savingsJson != null ? (jsonDecode(savingsJson) as List).map((i) => SavingItem.fromJson(i)).toList() : [];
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
    return {'incomes': incomes, 'expenses': expenses, 'savings': savings, 'recentlyDeleted': recentlyDeleted};
  }
}

class ThemeService with ChangeNotifier {
  final SharedPreferences _prefs;
  static const _themeKey = 'theme_mode';

  ThemeService(this._prefs);

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  void loadTheme() {
    final themeIndex = _prefs.getInt(_themeKey) ?? ThemeMode.system.index;
    _themeMode = ThemeMode.values[themeIndex];
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _prefs.setInt(_themeKey, _themeMode.index);
    notifyListeners();
  }
}

class AppThemes {
  static final ThemeData lightTheme = ThemeData(
    fontFamily: 'Inter',
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: Colors.grey[100],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.grey[100],
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.black87),
      titleTextStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.black87,
        fontSize: 20,
      ),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    fontFamily: 'Inter',
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: Colors.grey[900],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.grey[900],
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.grey[850],
    ),
    expansionTileTheme: ExpansionTileThemeData(
      backgroundColor: Colors.grey[850],
      collapsedBackgroundColor: Colors.grey[850],
      iconColor: Colors.white,
      collapsedIconColor: Colors.white70,
    ),
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _setupLogging(); // FIX: Initialize logging
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeService(prefs)..loadTheme(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    return MaterialApp(
      title: 'Financial Calculator',
      // FIX: Setup for I18n
      localizationsDelegates: const [
        _AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''), // English
      ],
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: themeService.themeMode,
      home: const ExpenseScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});
  @override
  _ExpenseScreenState createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  List<TransactionItem> _incomes = [];
  List<ExpenseItem> _expenses = [];
  List<SavingItem> _savings = [];
  List<DeletedItem> _recentlyDeleted = [];

  final LocalStorageService _storageService = LocalStorageService();

  bool _isIncomeExpanded = true;
  bool _isExpensesExpanded = true;
  bool _isSavingsExpanded = true;
  bool _isLoading = true;
  bool _initializationError = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _initializationError = false;
    });
    try {
      final data = await _storageService.loadData();
      setState(() {
        _incomes = data['incomes'] as List<TransactionItem>;
        _expenses = data['expenses'] as List<ExpenseItem>;
        _savings = data['savings'] as List<SavingItem>;
        _recentlyDeleted = data['recentlyDeleted'] as List<DeletedItem>;
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      _log.severe('Failed to load data from storage.', e, stackTrace);
      setState(() {
        _isLoading = false;
        _initializationError = true;
      });
    }
  }

  Future<void> _saveData() async {
    try {
      await _storageService.saveData(
        incomes: _incomes,
        expenses: _expenses,
        savings: _savings,
        recentlyDeleted: _recentlyDeleted,
      );
    } catch (e, stackTrace) {
      _log.severe('Failed to save data to storage.', e, stackTrace);
      final l10n = AppLocalizations.of(context)!;
      _showErrorSnackBar(l10n.couldNotSaveData);
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  String _formatCurrency(double amount, String? locale) {
    final formatLocale = locale ?? 'en_ZA';
    return NumberFormat.simpleCurrency(locale: formatLocale).format(amount);
  }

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
      _saveData();
    });
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.itemDeleted),
        action: SnackBarAction(label: l10n.undo, onPressed: () => _undoDelete()),
      ),
    );
  }

  void _undoDelete() {
    if (_recentlyDeleted.isEmpty) return;
    final lastDeleted = _recentlyDeleted.removeLast();
    _restoreItem(lastDeleted);
    setState(() {
      _saveData();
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

  void _deleteItemPermanently(DeletedItem itemToDelete) {
    setState(() {
      _recentlyDeleted.removeWhere((element) => element.item == itemToDelete.item);
      _saveData();
    });
  }

  void _navigateToHistory() async {
    final l10n = AppLocalizations.of(context)!;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoryScreen(
          l10n: l10n,
          deletedItems: List.from(_recentlyDeleted),
          onUndo: (item) {
            _restoreItem(item);
            _recentlyDeleted.remove(item);
            _saveData();
            setState(() {});
          },
          onDeletePermanently: (item) {
            _deleteItemPermanently(item);
          },
        ),
      ),
    );
    setState(() {});
  }

  void _shareSummary() {
    final l10n = AppLocalizations.of(context)!;
    final String? locale = Localizations.localeOf(context).toString();
    double totalIncome = _incomes.fold(0, (sum, item) => sum + item.amount);
    double totalExpenses = _expenses.fold(0, (sum, item) => sum + item.monthlyPayment);
    double totalSavings = _savings.fold(0, (sum, item) => sum + item.monthlyContribution);
    double amountLeft = totalIncome - totalExpenses - totalSavings;
    final summaryString = """
**${l10n.financialSummary}**
**${l10n.income.toUpperCase()}: ${_formatCurrency(totalIncome, locale)}**
${_incomes.map((i) => "- ${i.name}: ${_formatCurrency(i.amount, locale)}").join('\n')}
**${l10n.expenses.toUpperCase()}: ${_formatCurrency(totalExpenses, locale)}**
${_expenses.map((e) => "- ${e.name}: ${_formatCurrency(e.monthlyPayment, locale)}").join('\n')}
**${l10n.savings.toUpperCase()}: ${_formatCurrency(totalSavings, locale)}**
${_savings.map((s) => "- ${s.name}: ${_formatCurrency(s.monthlyContribution, locale)}").join('\n')}
--------------------
**${l10n.disposableIncome.toUpperCase()}: ${_formatCurrency(amountLeft, locale)}**
""";
    Share.share(summaryString);
  }

  void _showTransactionDialog({TransactionItem? item, required Function(String name, double amount) onSave}) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: item?.name);
    final amountController = TextEditingController(text: item?.amount.toString() ?? '');
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(item == null ? l10n.addIncome : l10n.editIncome),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: l10n.name),
                  validator: (value) => (value?.isEmpty ?? true) ? l10n.errorEnterName : null,
                ),
                TextFormField(
                  controller: amountController,
                  decoration: InputDecoration(labelText: l10n.amount),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                  validator: (value) {
                    if (value == null || value.isEmpty) return l10n.errorEnterAmount;
                    final number = double.tryParse(value);
                    if (number == null) return l10n.errorInvalidNumber;
                    if (number <= 0) return l10n.errorAmountPositive;
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  onSave(nameController.text, double.parse(amountController.text));
                  _saveData();
                  Navigator.of(context).pop();
                }
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }

  void _showExpenseDialog({ExpenseItem? item, required Function(String name, double totalAmount, double monthlyPayment, bool isPayoff) onSave}) {
    final l10n = AppLocalizations.of(context)!;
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
              title: Text(item == null ? l10n.addExpense : l10n.editExpense),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(labelText: l10n.name),
                        validator: (value) => (value?.isEmpty ?? true) ? l10n.errorEnterName : null,
                      ),
                      SwitchListTile(
                        title: Text(l10n.payoffExpense),
                        value: isPayoff,
                        onChanged: (bool value) => setStateInDialog(() => isPayoff = value),
                      ),
                      if (isPayoff)
                        TextFormField(
                          controller: totalAmountController,
                          decoration: InputDecoration(labelText: l10n.totalAmount),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                          validator: (value) {
                            if (isPayoff) {
                              if (value == null || value.isEmpty) return l10n.errorEnterTotal;
                              final number = double.tryParse(value);
                              if (number == null) return l10n.errorInvalidNumber;
                              if (number <= 0) return l10n.errorAmountPositive;
                            }
                            return null;
                          },
                        ),
                      TextFormField(
                        controller: monthlyPaymentController,
                        decoration: InputDecoration(labelText: isPayoff ? l10n.monthlyPayment : l10n.monthlyCost),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                        validator: (value) {
                          if (value == null || value.isEmpty) return l10n.errorEnterAmount;
                          final number = double.tryParse(value);
                          if (number == null) return l10n.errorInvalidNumber;
                          if (number <= 0) return l10n.errorAmountPositive;
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      onSave(
                        nameController.text,
                        double.tryParse(totalAmountController.text) ?? 0,
                        double.parse(monthlyPaymentController.text),
                        isPayoff,
                      );
                      _saveData();
                      Navigator.of(context).pop();
                    }
                  },
                  child: Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSavingDialog({SavingItem? item, required Function(String name, double monthlyContribution, SavingType type, double? goalAmount, int? periodInMonths) onSave}) {
    final l10n = AppLocalizations.of(context)!;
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
              title: Text(item == null ? l10n.addSavingPlan : l10n.editSavingPlan),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(labelText: l10n.name),
                        validator: (value) => (value?.isEmpty ?? true) ? l10n.errorEnterName : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(l10n.savingType, style: Theme.of(context).textTheme.titleSmall),
                      ),
                      SegmentedButton<SavingType>(
                        segments: [
                          ButtonSegment(value: SavingType.goalBased, label: Text(l10n.goal)),
                          ButtonSegment(value: SavingType.fixedPeriod, label: Text(l10n.period)),
                        ],
                        selected: {type},
                        onSelectionChanged: (Set<SavingType> newSelection) {
                          setStateInDialog(() => type = newSelection.first);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: monthlyContributionController,
                        decoration: InputDecoration(labelText: l10n.monthlyContribution),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                        validator: (value) {
                          if (value == null || value.isEmpty) return l10n.errorEnterContribution;
                          final number = double.tryParse(value);
                          if (number == null) return l10n.errorInvalidNumber;
                          if (number <= 0) return l10n.errorContributionPositive;
                          return null;
                        },
                      ),
                      if (type == SavingType.goalBased)
                        TextFormField(
                          controller: goalAmountController,
                          decoration: InputDecoration(labelText: l10n.savingGoalAmount),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                          validator: (value) {
                            if (type == SavingType.goalBased) {
                              if (value == null || value.isEmpty) return l10n.errorEnterGoal;
                              final number = double.tryParse(value);
                              if (number == null) return l10n.errorInvalidNumber;
                              if (number <= 0) return l10n.errorGoalPositive;
                            }
                            return null;
                          },
                        )
                      else
                        TextFormField(
                          controller: periodController,
                          decoration: InputDecoration(labelText: l10n.periodInMonths),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (value) {
                            if (type == SavingType.fixedPeriod) {
                              if (value == null || value.isEmpty) return l10n.errorEnterPeriod;
                              final number = int.tryParse(value);
                              if (number == null) return l10n.errorInvalidNumber;
                              if (number <= 0) return l10n.errorPeriodPositive;
                            }
                            return null;
                          },
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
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
                      _saveData();
                      Navigator.of(context).pop();
                    }
                  },
                  child: Text(l10n.save),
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
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_initializationError) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 60),
              const SizedBox(height: 20),
              Text(l10n.failedToLoadData, style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
                onPressed: _loadData,
              ),
            ],
          ),
        ),
      );
    }
    final String? locale = Localizations.localeOf(context).toString();
    double totalIncome = _incomes.fold(0, (sum, item) => sum + item.amount);
    double totalExpenses = _expenses.fold(0, (sum, item) => sum + item.monthlyPayment);
    double totalSavings = _savings.fold(0, (sum, item) => sum + item.monthlyContribution);
    double amountLeft = totalIncome - totalExpenses - totalSavings;
    final bool isPositive = amountLeft >= 0;

    final themeService = Provider.of<ThemeService>(context);

    return Scaffold(
      appBar: AppBar(
        leading: Switch(
          value: themeService.themeMode == ThemeMode.dark,
          onChanged: (value) {
            themeService.toggleTheme();
          },
          thumbIcon: MaterialStateProperty.resolveWith<Icon?>(
                (Set<MaterialState> states) {
              if (states.contains(MaterialState.selected)) {
                return const Icon(Icons.dark_mode);
              }
              return const Icon(Icons.light_mode);
            },
          ),
        ),
        title: Tooltip(
          message: l10n.dataBackupWarning,
          child: Text(l10n.financialSummary),
        ),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.share), onPressed: _shareSummary, tooltip: l10n.shareSummary),
          IconButton(icon: const Icon(Icons.history), onPressed: _navigateToHistory, tooltip: l10n.deletionHistory),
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

  ExpansionPanel _buildIncomePanel(BuildContext context, String? locale, double total) {
    final l10n = AppLocalizations.of(context)!;
    return ExpansionPanel(
      isExpanded: _isIncomeExpanded,
      headerBuilder: (BuildContext context, bool isExpanded) {
        return _buildPanelHeader(
          l10n: l10n,
          title: l10n.income,
          total: total,
          locale: locale,
          icon: Icons.account_balance_wallet_outlined,
          color: Theme.of(context).brightness == Brightness.dark ? Colors.blue.shade300 : Colors.blue,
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
    final l10n = AppLocalizations.of(context)!;
    return ExpansionPanel(
      isExpanded: _isExpensesExpanded,
      headerBuilder: (BuildContext context, bool isExpanded) {
        return _buildPanelHeader(
          l10n: l10n,
          title: l10n.expenses,
          total: total,
          locale: locale,
          icon: Icons.receipt_long_outlined,
          color: Theme.of(context).brightness == Brightness.dark ? Colors.orange.shade300 : Colors.orange,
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
    final l10n = AppLocalizations.of(context)!;
    return ExpansionPanel(
      isExpanded: _isSavingsExpanded,
      headerBuilder: (BuildContext context, bool isExpanded) {
        return _buildPanelHeader(
          l10n: l10n,
          title: l10n.savings,
          total: total,
          locale: locale,
          icon: Icons.savings_outlined,
          color: Theme.of(context).brightness == Brightness.dark ? Colors.purple.shade300 : Colors.purple,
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

  Widget _buildPanelHeader({required AppLocalizations l10n, required String title, required double total, required String? locale, required IconData icon, required Color color, required VoidCallback onAdd}) {
    return ListTile(
      leading: Icon(icon, size: 28, color: color),
      title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22), onPressed: () => onDelete(index)),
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
            subtitle: showPayoffDetails ? Text('Total: ${_formatCurrency(item.totalAmount, locale)} ・ $months months to pay off', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)) : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_formatCurrency(item.monthlyPayment, locale), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22), onPressed: () => onDelete(index)),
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
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22), onPressed: () => onDelete(index)),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildResultCard(double amount, bool isPositive, String? locale) {
    final l10n = AppLocalizations.of(context)!;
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
          Text(l10n.disposableIncome, style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(_formatCurrency(amount, locale), style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// --- History Screen Widget ---
class HistoryScreen extends StatefulWidget {
  final AppLocalizations l10n;
  final List<DeletedItem> deletedItems;
  final Function(DeletedItem) onUndo;
  final Function(DeletedItem) onDeletePermanently;

  const HistoryScreen({
    super.key,
    required this.l10n,
    required this.deletedItems,
    required this.onUndo,
    required this.onDeletePermanently,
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
      case Category.income:
        return Icons.account_balance_wallet_outlined;
      case Category.expense:
        return Icons.receipt_long_outlined;
      case Category.saving:
        return Icons.savings_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.l10n.deletionHistory),
      ),
      body: widget.deletedItems.isEmpty
          ? Center(child: Text(widget.l10n.noDeletedItems))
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
                  tooltip: widget.l10n.restoreItem,
                  onPressed: () {
                    widget.onUndo(deletedItem);
                    if (mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                  tooltip: widget.l10n.deletePermanently,
                  onPressed: () {
                    widget.onDeletePermanently(deletedItem);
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
