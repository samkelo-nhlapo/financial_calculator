import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:financial_calculator/core/utils/currency_helper.dart';

class AddItemDialog extends StatefulWidget {
  final String title;
  final Function(String name, double amount) onSave;
  final String? initialName;
  final double? initialAmount;
  final String locale;

  const AddItemDialog({
    super.key,
    required this.title,
    required this.onSave,
    required this.locale,
    this.initialName,
    this.initialAmount,
  });

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final intl.NumberFormat _numberFormat;
  late final String _currencySymbol;


  @override
  void initState() {
    super.initState();
    _numberFormat = intl.NumberFormat.currency(locale: widget.locale);
    _currencySymbol = CurrencyHelper.getCurrencySymbol(widget.locale);
    _nameController = TextEditingController(text: widget.initialName);
    _amountController = TextEditingController(
        text: widget.initialAmount != null
            ? _numberFormat.format(widget.initialAmount)
            : '',);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text;
      final amount = double.tryParse(_amountController.text) ?? 0.0;

      widget.onSave(name, amount);

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: _currencySymbol,
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*[,.]?\d*'))
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter an amount.';
                }
                final number = double.tryParse(value);
                if (number == null) {
                  return 'Please enter a valid number.';
                }
                if (number <= 0) {
                  return 'Please enter a positive amount.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: _submitForm,
          child: const Text('SAVE'),
        ),
      ],
    );
  }
}
