import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:flutter/material.dart';

/// A dynamic dialog for adding a new financial item (Income, Expense, or Saving).
///
/// This widget displays different input fields based on the [category] provided.
/// It includes form validation and returns a corresponding data model object
/// when the user submits the form.
class AddItemDialog extends StatefulWidget {
  final Category category;

  const AddItemDialog({super.key, required this.category});

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog> {
  // A GlobalKey to identify the form and enable validation.
  final _formKey = GlobalKey<FormState>();

  // Text editing controllers to manage form input.
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _totalAmountController = TextEditingController(); // For payoff expenses

  // State variables for dynamic fields.
  bool _isPayoffExpense = false; // For Expense category
  SavingType _savingType = SavingType.goalBased; // For Saving category

  // A map to get the correct title for the dialog.
  static const Map<Category, String> _titleMap = {
    Category.income: 'Add New Income',
    Category.expense: 'Add New Expense',
    Category.saving: 'Add New Saving',
  };

  @override
  void dispose() {
    // Clean up the controllers when the widget is disposed.
    _nameController.dispose();
    _amountController.dispose();
    _totalAmountController.dispose();
    super.dispose();
  }

  /// Handles the form submission.
  void _submitForm() {
    // Validate the form. If it's not valid, do nothing.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final name = _nameController.text;
    // Use double.tryParse for safe number conversion.
    final amount = double.tryParse(_amountController.text) ?? 0.0;

    dynamic newItem;

    switch (widget.category) {
      case Category.income:
        newItem = TransactionItem(
          name: name,
          amount: amount,
          icon: Icons.attach_money, // Default icon
        );
        break;
      case Category.expense:
        final totalAmount = double.tryParse(_totalAmountController.text) ?? 0.0;
        newItem = ExpenseItem(
          name: name,
          monthlyPayment: amount,
          totalAmount: _isPayoffExpense ? totalAmount : 0,
          isPayoff: _isPayoffExpense,
          icon: Icons.receipt_long, // Default icon
        );
        break;
      case Category.saving:
        newItem = SavingItem(
          name: name,
          monthlyContribution: amount,
          type: _savingType,
          icon: Icons.savings, // Default icon
        );
        break;
    }

    // Close the dialog and return the newly created item.
    Navigator.of(context).pop(newItem);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_titleMap[widget.category]!),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // --- Common Fields ---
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
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  // Dynamically change label text based on category
                  labelText: widget.category == Category.income
                      ? 'Amount'
                      : 'Monthly Amount',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              // --- Dynamic fields based on category ---
              if (widget.category == Category.expense) ..._buildExpenseFields(),
              if (widget.category == Category.saving) ..._buildSavingFields(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(), // Cancel
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submitForm, // Submit
          child: const Text('Add'),
        ),
      ],
    );
  }

  /// Builds the extra fields required only for the Expense category.
  List<Widget> _buildExpenseFields() {
    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Is this a payoff expense?'),
          Switch(
            value: _isPayoffExpense,
            onChanged: (value) {
              setState(() {
                _isPayoffExpense = value;
              });
            },
          ),
        ],
      ),
      // Only show the total amount field if it's a payoff expense
      if (_isPayoffExpense)
        TextFormField(
          controller: _totalAmountController,
          decoration: const InputDecoration(labelText: 'Total Amount to Pay Off'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            if (_isPayoffExpense) {
              if (value == null || value.isEmpty) {
                return 'Please enter the total amount';
              }
              if (double.tryParse(value) == null) {
                return 'Please enter a valid number';
              }
            }
            return null;
          },
        ),
    ];
  }

  /// Builds the extra fields required only for the Saving category.
  List<Widget> _buildSavingFields() {
    return [
      DropdownButtonFormField<SavingType>(
        initialValue: _savingType,
        decoration: const InputDecoration(labelText: 'Saving Type'),
        items: SavingType.values.map((type) {
          return DropdownMenuItem(
            value: type,
            // Display a user-friendly name, e.g., "Goal Based"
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
    ];
  }
}

// Helper extension to capitalize the first letter of a string.
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return "";
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
