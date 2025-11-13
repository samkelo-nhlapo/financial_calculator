import 'package:flutter/material.dart';
import '../../models/expense_item.dart';

// A specific callback that returns a fully-formed ExpenseItem.
typedef OnSaveExpense = void Function(ExpenseItem item);

/// A dialog specifically for adding or editing an [ExpenseItem].
///
/// It includes fields for debt payoff calculations, such as total amount owed
/// and payment frequency.
class AddExpenseDialog extends StatefulWidget {
  final String title;
  final OnSaveExpense onSave;

  /// An optional existing [ExpenseItem] to pre-fill the fields for editing.
  final ExpenseItem? item;

  const AddExpenseDialog({
    super.key,
    required this.title,
    required this.onSave,
    this.item,
  });

  @override
  State<AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends State<AddExpenseDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _paymentAmountController;
  late final TextEditingController _totalAmountController;

  late bool _isPayoff;
  late PaymentFrequency _frequency;

  @override
  void initState() {
    super.initState();
    // Pre-fill controllers and state from the existing item, if provided.
    _nameController = TextEditingController(text: widget.item?.name);
    _paymentAmountController = TextEditingController(text: widget.item?.monthlyPayment.toString());
    _totalAmountController = TextEditingController(text: widget.item?.totalAmount.toString());

    _isPayoff = widget.item?.isPayoff ?? false;
    _frequency = widget.item?.paymentFrequency ?? PaymentFrequency.monthly;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _paymentAmountController.dispose();
    _totalAmountController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text;
      final paymentAmount = double.tryParse(_paymentAmountController.text) ?? 0.0;
      final totalAmount = double.tryParse(_totalAmountController.text);

      // Create a new ExpenseItem. If editing, use copyWith to preserve id and createdAt.
      final newItem = (widget.item ?? ExpenseItem(name: '', icon: Icons.receipt, monthlyPayment: 0.0)).copyWith(
        name: name,
        monthlyPayment: paymentAmount,
        isPayoff: _isPayoff,
        totalAmount: _isPayoff ? totalAmount : 0.0,
        paymentFrequency: _isPayoff ? _frequency : PaymentFrequency.monthly,
      );

      widget.onSave(newItem);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => (v == null || v.isEmpty) ? 'Please enter a name.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _paymentAmountController,
                decoration: const InputDecoration(labelText: 'Payment Amount'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please enter an amount.';
                  final n = double.tryParse(v);
                  if (n == null) return 'Please enter a valid number.';
                  if (n <= 0) return 'Amount must be positive.';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                title: const Text('This is a debt payoff'),
                value: _isPayoff,
                onChanged: (value) => setState(() => _isPayoff = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => SizeTransition(sizeFactor: animation, child: child),
                child: _isPayoff
                    ? Column(
                  key: const ValueKey('payoff-fields'),
                  children: [
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _totalAmountController,
                      decoration: const InputDecoration(labelText: 'Total Amount Owed'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (!_isPayoff) return null;
                        if (v == null || v.isEmpty) return 'Please enter the total amount.';
                        final n = double.tryParse(v);
                        if (n == null) return 'Please enter a valid number.';
                        if (n <= 0) return 'Amount must be positive.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<PaymentFrequency>(
                      initialValue: _frequency,
                      decoration: const InputDecoration(labelText: 'Payment Frequency'),
                      items: PaymentFrequency.values
                          .map((f) => DropdownMenuItem(
                        value: f,
                        child: Text(f.name[0].toUpperCase() + f.name.substring(1)),
                      ))
                          .toList(),
                      onChanged: (value) => setState(() => _frequency = value ?? PaymentFrequency.monthly),
                    ),
                  ],
                )
                    : const SizedBox.shrink(key: ValueKey('no-payoff')),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('CANCEL')),
        ElevatedButton(onPressed: _submitForm, child: const Text('SAVE')),
      ],
    );
  }
}
