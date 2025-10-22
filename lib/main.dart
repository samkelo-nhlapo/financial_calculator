import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// --- Data Models ---

/// Represents a simple financial transaction for income.
class TransactionItem {String name;
double amount;
IconData icon;
TransactionItem({required this.name, required this.amount, required this.icon});
}

/// Represents a financial expense, which can be a recurring monthly cost
/// or a long-term debt with a payoff period.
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
}

/// Enum to define the type of saving plan.
enum SavingType { goalBased, fixedPeriod }

/// Represents a saving plan, which can be either goal-based or for a fixed period.
class SavingItem {
  String name;
  double monthlyContribution;
  IconData icon;
  SavingType type;

  // For GoalBased
  double? goalAmount;

  // For FixedPeriod
  int? periodInMonths;

  SavingItem({
    required this.name,
    required this.monthlyContribution,
    required this.icon,
    required this.type,
    this.goalAmount,
    this.periodInMonths,
  });

  /// Calculates months to reach a goal for GoalBased saving.
  int? get monthsToReachGoal {
    if (type != SavingType.goalBased || monthlyContribution <= 0 || goalAmount == null) return null;
    return (goalAmount! / monthlyContribution).ceil();
  }

  /// Calculates the total amount saved at the end of a period for FixedPeriod saving.
  double? get totalSavedAtEnd {
    if (type != SavingType.fixedPeriod || periodInMonths == null) return null;
    return monthlyContribution * periodInMonths!;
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

/// The main screen of the application, displaying the financial summary.
class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});
  @override
  _ExpenseScreenState createState() => _ExpenseScreenState();
}

/// The state for the [ExpenseScreen].
class _ExpenseScreenState extends State<ExpenseScreen> {
  // --- Data Lists ---
  final List<TransactionItem> _incomes = [
    TransactionItem(name: 'Main Salary', amount: 8500.0, icon: Icons.work_outline),
  ];

  final List<ExpenseItem> _expenses = [
    ExpenseItem(name: 'Car Loan', totalAmount: 7500.0, monthlyPayment: 750.0, icon: Icons.directions_car_outlined, isPayoff: true),
    ExpenseItem(name: 'Groceries', monthlyPayment: 1200.0, icon: Icons.shopping_cart_outlined, isPayoff: false),
  ];

  final List<SavingItem> _savings = [
    SavingItem(name: 'Vacation Fund', monthlyContribution: 500, icon: Icons.beach_access_outlined, type: SavingType.goalBased, goalAmount: 6000),
    SavingItem(name: 'Emergency Fund', monthlyContribution: 250, icon: Icons.shield_outlined, type: SavingType.fixedPeriod, periodInMonths: 12),
  ];

  String _formatCurrency(double amount, String? locale) {
    final formatLocale = locale ?? 'en_ZA';
    return NumberFormat.simpleCurrency(locale: formatLocale).format(amount);
  }

  // --- DIALOG AND EDITING LOGIC ---

  /// Shows a dialog to add or edit a simple transaction (Income).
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

  /// Shows a dialog to add or edit a detailed expense, with a toggle for payoff period.
  void _showExpenseDialog({
    ExpenseItem? item,
    required Function(String name, double totalAmount, double monthlyPayment, bool isPayoff) onSave,
  }) {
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

  /// Shows a dialog to add or edit a saving plan.
  void _showSavingDialog({
    SavingItem? item,
    required Function(String name, double monthlyContribution, SavingType type, double? goalAmount, int? periodInMonths) onSave,
  }) {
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
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              children: [
                const SizedBox(height: 10),
                _buildSimpleSectionCard(
                  title: 'Income',
                  total: totalIncome,
                  items: _incomes,
                  color: Colors.blue,
                  icon: Icons.account_balance_wallet_outlined,
                  onAdd: () => _showTransactionDialog(
                    onSave: (name, amount) => setState(() => _incomes.add(TransactionItem(name: name, amount: amount, icon: Icons.add_card))),
                  ),
                  onEdit: (index) => _showTransactionDialog(
                    item: _incomes[index],
                    onSave: (name, amount) => setState(() {
                      _incomes[index].name = name;
                      _incomes[index].amount = amount;
                    }),
                  ),
                  locale: locale,
                ),
                const SizedBox(height: 16),
                _buildExpenseSectionCard(
                  title: 'Expenses',
                  total: totalExpenses,
                  items: _expenses,
                  color: Colors.orange,
                  icon: Icons.receipt_long_outlined,
                  onAdd: () => _showExpenseDialog(
                    onSave: (name, totalAmount, monthlyPayment, isPayoff) => setState(() => _expenses.add(ExpenseItem(
                      name: name,
                      totalAmount: totalAmount,
                      monthlyPayment: monthlyPayment,
                      isPayoff: isPayoff,
                      icon: Icons.receipt_outlined,
                    ))),
                  ),
                  onEdit: (index) => _showExpenseDialog(
                    item: _expenses[index],
                    onSave: (name, totalAmount, monthlyPayment, isPayoff) => setState(() {
                      _expenses[index].name = name;
                      _expenses[index].totalAmount = totalAmount;
                      _expenses[index].monthlyPayment = monthlyPayment;
                      _expenses[index].isPayoff = isPayoff;
                    }),
                  ),
                  locale: locale,
                ),
                const SizedBox(height: 16),
                _buildSavingSectionCard(
                  title: 'Savings',
                  total: totalSavings,
                  items: _savings,
                  color: Colors.purple,
                  icon: Icons.savings_outlined,
                  onAdd: () => _showSavingDialog(
                    onSave: (name, monthlyContribution, type, goalAmount, periodInMonths) => setState(() => _savings.add(SavingItem(
                      name: name,
                      monthlyContribution: monthlyContribution,
                      type: type,
                      goalAmount: goalAmount,
                      periodInMonths: periodInMonths,
                      icon: Icons.savings,
                    ))),
                  ),
                  // *** FIX: Replaced _showTransactionDialog with _showSavingDialog ***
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
                  locale: locale,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: _buildResultCard(amountLeft, isPositive, locale),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  /// Card builder for Income.
  Widget _buildSimpleSectionCard({
    required String title,
    required double total,
    required List<TransactionItem> items,
    required IconData icon,
    required Color color,
    required VoidCallback onAdd,
    required Function(int) onEdit,
    required String? locale,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [Icon(icon, size: 24, color: color), const SizedBox(width: 8), Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade700))]),
              Text(_formatCurrency(total, locale), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
          const Divider(height: 20),
          ...List.generate(items.length, (index) {
            final item = items[index];
            return InkWell(
              onTap: () => onEdit(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [Icon(item.icon, size: 20, color: Colors.grey.shade500), const SizedBox(width: 8), Text(item.name, style: TextStyle(fontSize: 15, color: Colors.grey.shade600))]),
                    Text(_formatCurrency(item.amount, locale), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          Center(child: IconButton(icon: Icon(Icons.add_circle_outline, color: color, size: 28), onPressed: onAdd)),
        ],
      ),
    );
  }

  /// Dedicated card builder for the "Expenses" section.
  Widget _buildExpenseSectionCard({
    required String title,
    required double total,
    required List<ExpenseItem> items,
    required IconData icon,
    required Color color,
    required VoidCallback onAdd,
    required Function(int) onEdit,
    required String? locale,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [Icon(icon, size: 24, color: color), const SizedBox(width: 8), Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade700))]),
              Text(_formatCurrency(total, locale), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
          const Divider(height: 20),
          ...List.generate(items.length, (index) {
            final item = items[index];
            final months = item.monthsToPayOff;
            bool showPayoffDetails = item.isPayoff && months != null && months > 1;

            return InkWell(
              onTap: () => onEdit(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [Icon(item.icon, size: 20, color: Colors.grey.shade500), const SizedBox(width: 8), Text(item.name, style: TextStyle(fontSize: 15, color: Colors.grey.shade600))]),
                        Text(_formatCurrency(item.monthlyPayment, locale), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    if (showPayoffDetails)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0, left: 28.0, right: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total: ${_formatCurrency(item.totalAmount, locale)}', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                            Text('$months months to pay off', style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          Center(child: IconButton(icon: Icon(Icons.add_circle_outline, color: color, size: 28), onPressed: onAdd)),
        ],
      ),
    );
  }

  /// Dedicated card builder for the "Savings" section.
  Widget _buildSavingSectionCard({
    required String title,
    required double total,
    required List<SavingItem> items,
    required IconData icon,
    required Color color,
    required VoidCallback onAdd,
    required Function(int) onEdit,
    required String? locale,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [Icon(icon, size: 24, color: color), const SizedBox(width: 8), Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade700))]),
              Text(_formatCurrency(total, locale), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
          const Divider(height: 20),
          ...List.generate(items.length, (index) {
            final item = items[index];
            Widget? details;

            if (item.type == SavingType.goalBased && item.monthsToReachGoal != null) {
              details = Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Goal: ${_formatCurrency(item.goalAmount!, locale)}', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                  Text('${item.monthsToReachGoal} months to goal', style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                ],
              );
            } else if (item.type == SavingType.fixedPeriod && item.totalSavedAtEnd != null) {
              details = Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${item.periodInMonths} month period', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                  Text('Ends at: ${_formatCurrency(item.totalSavedAtEnd!, locale)}', style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                ],
              );
            }

            return InkWell(
              onTap: () => onEdit(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [Icon(item.icon, size: 20, color: Colors.grey.shade500), const SizedBox(width: 8), Text(item.name, style: TextStyle(fontSize: 15, color: Colors.grey.shade600))]),
                        Text(_formatCurrency(item.monthlyContribution, locale), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    if (details != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0, left: 28.0, right: 4.0),
                        child: details,
                      ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          Center(child: IconButton(icon: Icon(Icons.add_circle_outline, color: color, size: 28), onPressed: onAdd)),
        ],
      ),
    );
  }

  /// The result card at the bottom of the screen.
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
