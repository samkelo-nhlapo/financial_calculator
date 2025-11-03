// lib/features/finance/widgets/dialogs/add_item_dialog.dart

import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import for date formatting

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

  bool _isPayoffExpense = false;
  SavingType _savingType = SavingType.general;
  PaymentFrequency _paymentFrequency = PaymentFrequency.monthly;
  DateTime? _selectedDate;
  bool _isEditing = false;
  GoalCalculationType _goalCalcType = GoalCalculationType.byContribution;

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
          final totalAmount =
              double.tryParse(_totalAmountController.text) ?? 0.0;
          double monthlyContribution = 0.0;
          DateTime? targetDate;

          if (_goalCalcType == GoalCalculationType.byDate) {
            targetDate = _selectedDate;
            if (targetDate != null) {
              final now = DateTime.now();
              final monthsDifference = (targetDate.year - now.year) * 12 + targetDate.month - now.month;
              monthlyContribution = (monthsDifference > 0) ? totalAmount / monthsDifference : totalAmount;
            } else {
              monthlyContribution = totalAmount; // Fallback if date is somehow null
            }
          } else {
            monthlyContribution = double.tryParse(_amountController.text) ?? 0.0;
          }

          newItem = SavingItem(
            name: name,
            monthlyContribution: monthlyContribution,
            type: _savingType,
            icon: _isEditing ? widget.itemToEdit.icon : Icons.savings,
            totalAmount: totalAmount,
            targetDate: targetDate,
          );
        } else {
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

  String _getTitle(AppLocalizations l10n) {
    switch (widget.category) {
      case Category.income:
        return _isEditing ? l10n.editIncome : l10n.addIncome;
      case Category.expense:
        return _isEditing ? l10n.editExpense : l10n.addExpense;
      case Category.saving:
        return _isEditing ? l10n.editSavingPlan : l10n.addSavingPlan;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(_getTitle(l10n)),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('name_field'),
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.name),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.errorEnterName;
                  }
                  return null;
                },
              ),
              if (widget.category == Category.saving) ..._buildSavingFields(l10n),
              if (widget.category == Category.expense) ..._buildExpenseFields(l10n),
              if (widget.category == Category.income) ..._buildIncomeFields(l10n),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel.toUpperCase()),
        ),
        ElevatedButton(
          onPressed: _submitForm,
          child: Text(l10n.save.toUpperCase()),
        ),
      ],
    );
  }

  // SOLUTION: This method now uses the localization keys from your app_en.arb file.
  List<Widget> _buildSavingFields(AppLocalizations l10n) {
    return [
      DropdownButtonFormField<SavingType>(
        initialValue: _savingType,
        decoration: InputDecoration(labelText: l10n.savingType), // Correct key
        items: SavingType.values.map((type) {
          return DropdownMenuItem(
            value: type,
            // Simple string manipulation to format the enum name
            child: Text(type.name == 'goalBased' ? 'Goal-Based' : 'General'),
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
        ..._buildSavingGoalFields(l10n)
      else
        TextFormField(
          controller: _amountController,
          decoration: InputDecoration(labelText: l10n.monthlyContribution), // Correct key
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            if (value == null || value.isEmpty) return l10n.errorEnterContribution; // Correct key
            final n = double.tryParse(value);
            if (n == null) return l10n.errorInvalidNumber;
            if (n <= 0) return l10n.errorContributionPositive; // Correct key
            return null;
          },
        ),
    ];
  }

  // SOLUTION: This helper method is also updated to use your keys.
  List<Widget> _buildSavingGoalFields(AppLocalizations l10n) {
    // NOTE: 'byAmount' and 'byDate' don't exist in your .arb file.
    // I'm using "Goal" and "Period" as reasonable substitutes from your file.
    // You may want to add more specific keys like "Calculate by Amount" later.
    return [
      const SizedBox(height: 16),
      SegmentedButton<GoalCalculationType>(
        segments: [
          ButtonSegment(value: GoalCalculationType.byContribution, label: Text(l10n.amount)), // Using 'Amount'
          ButtonSegment(value: GoalCalculationType.byDate, label: Text(l10n.period)),         // Using 'Period'
        ],
        selected: {_goalCalcType},
        onSelectionChanged: (Set<GoalCalculationType> newSelection) {
          setState(() {
            _goalCalcType = newSelection.first;
          });
        },
      ),
      const SizedBox(height: 8),
      TextFormField(
        controller: _totalAmountController,
        decoration: InputDecoration(labelText: l10n.savingGoalAmount), // Correct key
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          if (value == null || value.isEmpty) return l10n.errorEnterGoal; // Correct key
          final n = double.tryParse(value);
          if (n == null) return l10n.errorInvalidNumber;
          if (n <= 0) return l10n.errorGoalPositive; // Correct key
          return null;
        },
      ),
      if (_goalCalcType == GoalCalculationType.byContribution)
        TextFormField(
          controller: _amountController,
          decoration: InputDecoration(labelText: l10n.monthlyContribution), // Correct key
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            if (value == null || value.isEmpty) return l10n.errorEnterContribution; // Correct key
            final n = double.tryParse(value);
            if (n == null) return l10n.errorInvalidNumber;
            if (n <= 0) return l10n.errorContributionPositive; // Correct key
            return null;
          },
        )
      else // byDate
        FormField<DateTime>(
          validator: (value) {
            // NOTE: 'errorSelectDate' doesn't exist. Using a generic one for now.
            if (_selectedDate == null) return l10n.errorEnterPeriod;
            return null;
          },
          builder: (FormFieldState<DateTime> state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    // NOTE: 'selectTargetDate' doesn't exist. Using a generic one.
                    _selectedDate == null
                        ? l10n.periodInMonths // Generic but available
                        : 'Target: ${DateFormat.yMMMd().format(_selectedDate!)}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () async {
                      await _selectDate(context);
                      state.didChange(_selectedDate); // Manually trigger validation
                    },
                  ),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0, top: 5.0),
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

  List<Widget> _buildIncomeFields(AppLocalizations l10n) {
    return [
      TextFormField(
        key: const Key('amount_field'),
        controller: _amountController,
        decoration: InputDecoration(labelText: l10n.amount),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          if (value == null || value.isEmpty) return l10n.errorEnterAmount;
          final number = double.tryParse(value);
          if (number == null) return l10n.errorInvalidNumber;
          if (number <= 0) return l10n.errorAmountPositive;
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildExpenseFields(AppLocalizations l10n) {
    return [
      TextFormField(
        controller: _amountController,
        decoration: InputDecoration(
          labelText: _isPayoffExpense ? l10n.monthlyPayment : l10n.monthlyCost,
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          if (value == null || value.isEmpty) return l10n.errorEnterAmount;
          final n = double.tryParse(value);
          if (n == null) return l10n.errorInvalidNumber;
          if (n <= 0) return l10n.errorAmountPositive;
          return null;
        },
      ),
      SwitchListTile(
        title: Text(l10n.payoffExpense),
        value: _isPayoffExpense,
        onChanged: (value) => setState(() => _isPayoffExpense = value),
        contentPadding: EdgeInsets.zero,
      ),
      if (_isPayoffExpense) ...[
        TextFormField(
          controller: _totalAmountController,
          decoration: InputDecoration(labelText: l10n.totalAmount),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            if (_isPayoffExpense) {
              if (value == null || value.isEmpty) return l10n.errorEnterTotal;
              final n = double.tryParse(value);
              if (n == null) return l10n.errorInvalidNumber;
              if (n <= 0) return l10n.errorAmountPositive;
            }
            return null;
          },
        ),
      ],
    ];
  }
}
