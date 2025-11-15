import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:financial_calculator/l10n/app_localizations.dart';
import '../../models/expense_item.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';


typedef OnSaveExpense = void Function(ExpenseItem item);

class AddExpenseDialog extends StatefulWidget {
  final String title;
  final OnSaveExpense onSave;
  final ExpenseItem? item;
  final String locale;

  const AddExpenseDialog({
    super.key,
    required this.title,
    required this.onSave,
    required this.locale,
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

  // Use the locale from widget instead of defaultLocale
  late final intl.NumberFormat _numberFormat;


  @override
  void initState() {
    super.initState();
    // Initialize number format with the provided locale
    _numberFormat = intl.NumberFormat.currency(locale: widget.locale);

    _nameController = TextEditingController(text: widget.item?.name);

    _paymentAmountController = TextEditingController(
      text: widget.item?.monthlyPayment != null ? _numberFormat.format(widget.item!.monthlyPayment) : '',);

    _totalAmountController = TextEditingController(
        text: widget.item?.totalAmount != null ? _numberFormat.format(widget.item!.totalAmount) : '');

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
      final paymentAmount = _numberFormat.parse(_paymentAmountController.text).toDouble();
      final totalAmount = double.tryParse(_totalAmountController.text);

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
    final l10n = AppLocalizations.of(context)!;
    final currencySymbol = CurrencyHelper.getCurrencySymbol(widget.locale); // Get currency symbol
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.name),
                validator: (v) => (v == null || v.isEmpty) ? l10n.errorEnterName : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _paymentAmountController,
                decoration: InputDecoration(
                    labelText: l10n.monthlyPayment,
                    suffixText: currencySymbol, // Add currency symbol as prefix
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*[,.]?\d*'))],
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.errorEnterAmount;
                  final n = double.tryParse(v);
                  if (n == null) return l10n.errorAmountPositive;
                  if (n <= 0) return l10n.errorInvalidNumber;
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                title: Text(l10n.payoffExpense),
                value: _isPayoff,
                onChanged: (value) => setState(() => _isPayoff = value),
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => SizeTransition(sizeFactor: animation, child: child),
                child: _isPayoff
                    ? Column(
                  key: const ValueKey('payoff-fields'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _totalAmountController,
                      decoration: InputDecoration(
                          labelText: l10n.totalAmount,
                          prefixText: currencySymbol,
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*[,.]?\d*'))],
                      validator: (v) {
                        if (!_isPayoff) return null;
                        if (v == null || v.isEmpty) return l10n.errorEnterTotal;
                        final n = double.tryParse(v);
                        if (n == null) return l10n.errorInvalidNumber;
                        if (n <= 0) return l10n.errorAmountPositive;
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'Payment Frequency',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),

                    SegmentedButton<PaymentFrequency>(
                      showSelectedIcon: false,
                      segments: const <ButtonSegment<PaymentFrequency>>[
                        ButtonSegment(
                          value: PaymentFrequency.daily,
                          label: Text('Daily'),
                        ),
                        ButtonSegment(
                          value: PaymentFrequency.weekly,
                          label: Text('Weekly'),
                        ),
                        ButtonSegment(
                          value: PaymentFrequency.monthly,
                          label: Text('Monthly'),
                        ),
                      ],
                      selected: {_frequency},
                      onSelectionChanged: (newSelection) {
                        setState(() {
                          _frequency = newSelection.first;
                        });
                      },
                      style: const ButtonStyle(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity(horizontal: -1, vertical: -1),
                        alignment: Alignment.center,
                      ),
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
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel.toUpperCase())),
        ElevatedButton(onPressed: _submitForm, child: Text(l10n.save.toUpperCase())),
      ],
    );
  }
}
