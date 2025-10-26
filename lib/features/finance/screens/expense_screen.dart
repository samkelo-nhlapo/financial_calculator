// lib/features/finance/screens/expense_screen.dart
import 'package:financial_calculator/features/finance/widgets/themed_app_bar.dart';
import 'package:provider/provider.dart'; // Make sure provider is also imported
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
//import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/local_storage_service.dart';
//import '../../../core/services/theme_service.dart';
import '../../../core/utils/logger.dart';
import '../../../l10n/app_localizations.dart';
import '../models/category.dart';
import '../models/deleted_item.dart';
import '../models/expense_item.dart';
import '../models/saving_item.dart';
import '../models/transaction_item.dart';
import 'history_screen.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});
  @override
  createState() => _ExpenseScreenState();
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
    setupLogging(showErrorDialog: (title, content) {
      if (mounted) {
        _showErrorDialog(title, content);
      }
    });
    _loadData();
  }

  void _showErrorDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('An Error Occurred'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                  "A critical error occurred. Please help us fix it by sending the error report to the developer."),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(127),
                child: SelectableText(
                  content,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('CLOSE'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          FilledButton(
            child: const Text('SEND REPORT'),
            onPressed: () {
              final emailUri = Uri(
                scheme: 'mailto',
                path: 'samkelo.nhlapo@gmail.com',
                query:
                'subject=Financial Calculator App - Error Report&body=${Uri.encodeComponent(content)}',
              );
              // Fixed: Use ShareParams with SharePlus.instance
              SharePlus.instance.share(ShareParams(text: emailUri.toString()));
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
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
      log.severe('Failed to load data from storage.', e, stackTrace);
      setState(() {
        _isLoading = false;
        _initializationError = true;
      });
    }
  }

  Future<void> _saveData() async {
    final l10n = AppLocalizations.of(context)!;
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      await _storageService.saveData(
        incomes: _incomes,
        expenses: _expenses,
        savings: _savings,
        recentlyDeleted: _recentlyDeleted,
      );
    } catch (e, stackTrace) {
      log.severe('Failed to save data to storage.', e, stackTrace);
      //final l10n = AppLocalizations.of(context)!;
      if (mounted) {
        //_showErrorSnackBar(l10n.couldNotSaveData);
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text(l10n.couldNotSaveData),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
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
    setState(() {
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
    });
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
          },
          onDeletePermanently: (item) {
            _deleteItemPermanently(item);
            setState(() {});
          },
        ),
      ),
    );
    setState(() {});
  }

  void _shareSummary(BuildContext buttonContext) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final String locale = Localizations.localeOf(context).toString();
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

      final box = buttonContext.findRenderObject() as RenderBox?;
      final rect = box != null ? box.localToGlobal(Offset.zero) & box.size : null;

      // Fixed: Use ShareParams with SharePlus.instance
      await SharePlus.instance.share(ShareParams(
        text: summaryString,
        sharePositionOrigin: rect,
      ));
    } catch (e, stackTrace) {
      log.severe('Failed to share summary', e, stackTrace);
      _showErrorSnackBar(l10n.shareFailed);
    }
  }

  void _showTransactionDialog({TransactionItem? item}) {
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
                  final newName = nameController.text;
                  final newAmount = double.parse(amountController.text);
                  setState(() {
                    if (item == null) {
                      _incomes.add(TransactionItem(
                          name: newName,
                          amount: newAmount,
                          icon: Icons.add_card));
                    } else {
                      final index = _incomes.indexOf(item);
                      if(index != -1) {
                        _incomes[index] = TransactionItem(name: newName, amount: newAmount, icon: item.icon);
                      }
                    }
                  });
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

  void _showExpenseDialog({ExpenseItem? item}) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: item?.name);
    final totalAmountController = TextEditingController(text: item?.totalAmount.toString() ?? '');
    final monthlyPaymentController =
    TextEditingController(text: item?.monthlyPayment.toString() ?? '');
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
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))
                          ],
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
                        decoration: InputDecoration(
                            labelText: isPayoff ? l10n.monthlyPayment : l10n.monthlyCost),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))
                        ],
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
                      final newExpense = ExpenseItem(
                          name: nameController.text,
                          totalAmount: double.tryParse(totalAmountController.text) ?? 0,
                          monthlyPayment: double.parse(monthlyPaymentController.text),
                          isPayoff: isPayoff,
                          icon: item?.icon ?? Icons.receipt_outlined,);
                      setState(() {
                        if (item == null) {
                          _expenses.add(newExpense);
                        } else {
                          final index = _expenses.indexOf(item);
                          if(index != -1) {
                            _expenses[index] = newExpense;
                          }
                        }
                      });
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

  void _showSavingDialog({SavingItem? item}) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: item?.name);
    final monthlyContributionController =
    TextEditingController(text: item?.monthlyContribution.toString() ?? '');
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
                      final newSavingItem = SavingItem(
                          name: nameController.text,
                          monthlyContribution: double.parse(monthlyContributionController.text),
                          goalAmount: double.tryParse(goalAmountController.text),
                          periodInMonths: int.tryParse(periodController.text),
                          type: type,
                          icon: item?.icon ?? Icons.savings_outlined,
                      );
                      setState(() {
                        if (item == null) {
                          _savings.add(newSavingItem);
                        } else {
                          final index = _savings.indexOf(item);
                          if(index != -1){
                            _savings[index] = newSavingItem;
                          }
                        }
                      });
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
        appBar: ThemedAppBar(
          title: 'Financial Calculator',
            actions: [
              IconButton(
                icon: const Icon(Icons.brightness_6),
                onPressed: () {
                  final themeService = Provider.of<ThemeService>(context, listen: false);
                  final isDarkMode = themeService.themeMode == ThemeMode.dark;
                  themeService.setTheme(isDarkMode ? ThemeMode.light : ThemeMode.dark);
                },
              )
            ]
        ),
          body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 60),
                const SizedBox(height: 20),
                Text(l10n.failedToLoadData,
                    style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                  onPressed: _loadData,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final String locale = Localizations.localeOf(context).toString();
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
            themeService.setTheme(value ? ThemeMode.dark : ThemeMode.light);
          },
          thumbIcon: WidgetStateProperty.resolveWith<Icon?>(
                (Set<WidgetState> states) {
              if (states.contains(WidgetState.selected)) {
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
          Builder(
            builder: (buttonContext) {
              return IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: () => _shareSummary(buttonContext),
                  tooltip: l10n.shareSummary);
            },
          ),
          IconButton(
              icon: const Icon(Icons.history),
              onPressed: _navigateToHistory,
              tooltip: l10n.deletionHistory),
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
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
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
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.blue.shade300
              : Colors.blue,
          onAdd: () => _showTransactionDialog(),
        );
      },
      body: _buildSimplePanelBody(
        items: _incomes,
        locale: locale,
        onEdit: (index) => _showTransactionDialog(item: _incomes[index]),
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
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.orange.shade300
              : Colors.orange,
          onAdd: () => _showExpenseDialog(),
        );
      },
      body: _buildExpensePanelBody(
        items: _expenses,
        locale: locale,
        onEdit: (index) => _showExpenseDialog(item: _expenses[index]),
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
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.purple.shade300
              : Colors.purple,
          onAdd: () => _showSavingDialog(),
        );
      },
      body: _buildSavingPanelBody(
        items: _savings,
        locale: locale,
        onEdit: (index) => _showSavingDialog(item: _savings[index]),
        onDelete: (index) => _deleteItem(index, Category.saving),
      ),
    );
  }

  Widget _buildPanelHeader(
      {required AppLocalizations l10n,
        required String title,
        required double total,
        required String? locale,
        required IconData icon,
        required Color color,
        required VoidCallback onAdd}) {
    return ListTile(
      leading: Icon(icon, size: 28, color: color),
      title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_formatCurrency(total, locale),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          IconButton(
            icon: Icon(Icons.add_circle_outline, color: color, size: 28),
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }

  Widget _buildSimplePanelBody(
      {required List<TransactionItem> items,
        required String? locale,
        required Function(int) onEdit,
        required Function(int) onDelete}) {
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
                Text(_formatCurrency(item.amount, locale),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                    onPressed: () => onDelete(index)),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildExpensePanelBody(
      {required List<ExpenseItem> items,
        required String? locale,
        required Function(int) onEdit,
        required Function(int) onDelete}) {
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
                ? Text('Total: ${_formatCurrency(item.totalAmount, locale)} ・ $months months to pay off',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500))
                : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_formatCurrency(item.monthlyPayment, locale),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                    onPressed: () => onDelete(index)),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSavingPanelBody(
      {required List<SavingItem> items,
        required String? locale,
        required Function(int) onEdit,
        required Function(int) onDelete}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0).copyWith(bottom: 16.0),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          Widget? subtitle;
          if (item.type == SavingType.goalBased && item.monthsToReachGoal != null) {
            subtitle = Text(
                'Goal: ${_formatCurrency(item.goalAmount!, locale)} ・ ${item.monthsToReachGoal} months to goal',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500));
          } else if (item.type == SavingType.fixedPeriod && item.totalSavedAtEnd != null) {
            subtitle = Text(
                '${item.periodInMonths} month period ・ Ends at: ${_formatCurrency(item.totalSavedAtEnd!, locale)}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500));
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
                Text(_formatCurrency(item.monthlyContribution, locale),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                    onPressed: () => onDelete(index)),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildResultCard(double amount, bool isPositive, String? locale) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isPositive
                ? [Colors.green.shade300, Colors.green.shade500]
                : [Colors.red.shade300, Colors.red.shade500],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          title: Text(
            l10n.disposableIncome,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Text(
            _formatCurrency(amount, locale),
            style: const TextStyle(
              fontSize: 36,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}