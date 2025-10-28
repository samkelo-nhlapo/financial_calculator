import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Enum to define how the savings goal is calculated
enum GoalCalculationType { byContribution, byDate }

class AddItemDialog extends StatefulWidget {
  final Category category;
  final dynamic itemToEdit;

  const AddItemDialog({super.key, required this.category, this.itemToEdit});

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _totalAmountController = TextEditingController();

  // State for dynamic fields
  bool _isPayoffExpense = false;
  SavingType _savingType = SavingType.general;
  PaymentFrequency _paymentFrequency = PaymentFrequency.monthly;
  DateTime? _selectedDate;
  bool _isEditing = false;
  // State for the savings goal calculation choice
  GoalCalculationType _goalCalcType = GoalCalculationType.byContribution;

  static final Map<Category, Map<bool, String>> _titleMap = {
    Category.income: {false: 'Add New Income', true: 'Edit Income'},
    Category.expense: {false: 'Add New Expense', true: 'Edit Expense'},
    Category.saving: {false: 'Add New Saving', true: 'Edit Saving'},
  };

  @override
  void initState() {
    super.initState();
    if (widget.itemToEdit != null) {
      _isEditing = true;
      final item = widget.itemToEdit;
      _nameController.text = item.name;

      if (item is TransactionItem) {
        _amountController.text = item.amount.toString();
      } else if (item is ExpenseItem) {
        _amountController.text = item.monthlyPayment.toString();
        _isPayoffExpense = item.isPayoff;
        if (item.isPayoff) {
          _totalAmountController.text = item.totalAmount.toString();
          _paymentFrequency = item.paymentFrequency;
        }
      } else if (item is SavingItem) {
        _savingType = item.type;
        if (item.type == SavingType.goalBased) {
          _totalAmountController.text = item.totalAmount.toString();
          // Determine which calculation type was used when the item was created
          if (item.targetDate != null) {
            _goalCalcType = GoalCalculationType.byDate;
            _selectedDate = item.targetDate;
          } else {
            _goalCalcType = GoalCalculationType.byContribution;
            _amountController.text = item.monthlyContribution.toString();
          }
        } else {
          _amountController.text = item.monthlyContribution.toString();
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _totalAmountController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final name = _nameController.text;
    dynamic newItem;

    switch (widget.category) {
      case Category.income:
        newItem = TransactionItem(
          name: name,
          amount: double.tryParse(_amountController.text) ?? 0.0,
          icon: _isEditing ? widget.itemToEdit.icon : Icons.attach_money,
        );
        break;
      case Category.expense:
        final totalAmount = double.tryParse(_totalAmountController.text) ?? 0.0;
        newItem = ExpenseItem(
          name: name,
          monthlyPayment: double.tryParse(_amountController.text) ?? 0.0,
          totalAmount: _isPayoffExpense ? totalAmount : 0,
          isPayoff: _isPayoffExpense,
          icon: _isEditing ? widget.itemToEdit.icon : Icons.receipt_long,
          paymentFrequency:
          _isPayoffExpense ? _paymentFrequency : PaymentFrequency.monthly,
        );
        break;
      case Category.saving:
        if (_savingType == SavingType.goalBased) {
          final totalAmount = double.tryParse(_totalAmountController.text) ?? 0.0;
          double monthlyContribution = 0.0;
          DateTime? targetDate;

          // Create the item based on the chosen calculation type
          if (_goalCalcType == GoalCalculationType.byDate) {
            targetDate = _selectedDate;
            final now = DateTime.now();
            final monthsDifference = (targetDate!.year - now.year) * 12 + targetDate.month - now.month;
            monthlyContribution = (monthsDifference > 0) ? totalAmount / monthsDifference : totalAmount;
          } else { // byContribution
            monthlyContribution = double.tryParse(_amountController.text) ?? 0.0;
            // targetDate remains null
          }

          newItem = SavingItem(
            name: name,
            monthlyContribution: monthlyContribution,
            type: _savingType,
            icon: _isEditing ? widget.itemToEdit.icon : Icons.savings,
            totalAmount: totalAmount,
            targetDate: targetDate, // Will be null if calculated by contribution
          );
        } else { // General Saving
          newItem = SavingItem(
            name: name,
            monthlyContribution: double.tryParse(_amountController.text) ?? 0.0,
            type: _savingType,
            icon: _isEditing ? widget.itemToEdit.icon : Icons.savings,
          );
        }
        break;
    }
    Navigator.of(context).pop(newItem);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_titleMap[widget.category]![_isEditing]!),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),
              if (widget.category == Category.saving) ..._buildSavingFields(),
              if (widget.category == Category.expense) ..._buildExpenseFields(),
              if (widget.category == Category.income) ..._buildIncomeFields(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CANCEL')),
        ElevatedButton(
            onPressed: _submitForm, child: Text(_isEditing ? 'SAVE' : 'ADD')),
      ],
    );
  }

  List<Widget> _buildIncomeFields() {
    // ... (This method is correct and unchanged)
    return [
      TextFormField(
        controller: _amountController,
        decoration: const InputDecoration(labelText: 'Amount'),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter an amount';
          }
          if (double.tryParse(value) == null || double.parse(value) <= 0) {
            return 'Please enter a positive number';
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildExpenseFields() {
    // ... (This method is correct and unchanged)
    return [
      TextFormField(
        controller: _amountController,
        decoration: InputDecoration(
          labelText: _isPayoffExpense ? 'Payment Amount' : 'Monthly Amount',
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter an amount';
          }
          if (double.tryParse(value) == null || double.parse(value) <= 0) {
            return 'Please enter a positive number';
          }
          return null;
        },
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Is this a payoff expense?'),
          Switch(
            value: _isPayoffExpense,
            onChanged: (value) => setState(() => _isPayoffExpense = value),
          ),
        ],
      ),
      if (_isPayoffExpense) ...[
        TextFormField(
          controller: _totalAmountController,
          decoration: const InputDecoration(labelText: 'Total Amount to Pay Off'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            if (_isPayoffExpense) {
              if (value == null || value.isEmpty) {
                return 'Please enter the total amount';
              }
              if (double.tryParse(value) == null || double.parse(value) <= 0) {
                return 'Please enter a positive number';
              }
            }
            return null;
          },
        ),
        DropdownButtonFormField<PaymentFrequency>(
          initialValue: _paymentFrequency,
          decoration: const InputDecoration(labelText: 'Payment Frequency'),
          items: PaymentFrequency.values.map((frequency) {
            return DropdownMenuItem(
              value: frequency,
              child: Text(frequency.name[0].toUpperCase() + frequency.name.substring(1)),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _paymentFrequency = value);
            }
          },
        ),
      ],
    ];
  }

  List<Widget> _buildSavingFields() {
    return [
      DropdownButtonFormField<SavingType>(
        initialValue: _savingType,
        decoration: const InputDecoration(labelText: 'Saving Type'),
        items: SavingType.values.map((type) {
          return DropdownMenuItem(
            value: type,
            child: Text(type.name.replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(1)}').trim().capitalize()),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _savingType = value;
            });
          }
        },
      ),
      if (_savingType == SavingType.goalBased)
        ..._buildSavingGoalFields()
      else
      // Field for General Saving
        TextFormField(
          controller: _amountController,
          decoration: const InputDecoration(labelText: 'Monthly Contribution'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter an amount';
            }
            if (double.tryParse(value) == null || double.parse(value) <= 0) {
              return 'Please enter a positive number';
            }
            return null;
          },
        ),
    ];
  }

  List<Widget> _buildSavingGoalFields() {
    return [
      const SizedBox(height: 16),
      // The chooser for calculation type
      SegmentedButton<GoalCalculationType>(
        segments: const [
          ButtonSegment(value: GoalCalculationType.byContribution, label: Text('By Amount')),
          ButtonSegment(value: GoalCalculationType.byDate, label: Text('By Date')),
        ],
        selected: {_goalCalcType},
        onSelectionChanged: (Set<GoalCalculationType> newSelection) {
          setState(() {
            _goalCalcType = newSelection.first;
          });
        },
      ),
      const SizedBox(height: 8),
      // Always show Total Goal Amount for goal-based savings
      TextFormField(
        controller: _totalAmountController,
        decoration: const InputDecoration(labelText: 'Total Goal Amount'),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter the total goal amount';
          }
          if (double.tryParse(value) == null || double.parse(value) <= 0) {
            return 'Please enter a positive number';
          }
          return null;
        },
      ),
      // Conditionally show either the amount field or the date picker
      if (_goalCalcType == GoalCalculationType.byContribution)
        TextFormField(
          controller: _amountController,
          decoration: const InputDecoration(labelText: 'Monthly Contribution'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter an amount';
            }
            if (double.tryParse(value) == null || double.parse(value) <= 0) {
              return 'Please enter a positive number';
            }
            return null;
          },
        )
      else // for GoalCalculationType.byDate
        FormField<DateTime>(
          validator: (value) {
            if (_selectedDate == null) {
              return 'Please select a target date';
            }
            return null;
          },
          builder: (FormFieldState<DateTime> state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedDate == null
                          ? 'Select Target Date'
                          : 'Target: ${DateFormat.yMMMd().format(_selectedDate!)}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        await _selectDate(context);
                        state.didChange(_selectedDate);
                      },
                      tooltip: 'Select Target Date',
                    ),
                  ],
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 5.0),
                    child: Text(
                      state.errorText!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
    ];
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return "";
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
