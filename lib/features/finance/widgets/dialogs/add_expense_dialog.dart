import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:financial_calculator/l10n/app_localizations.dart';
import '../../models/expense_item.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/core/widgets/glass_dialog.dart';

typedef OnSaveExpense = void Function(ExpenseItem item);

class AddExpenseDialog extends StatefulWidget {
  final String title;
  final OnSaveExpense onSave;
  final ExpenseItem? item;
  final String locale;
  final String? currencyCode;

  const AddExpenseDialog({
    super.key,
    required this.title,
    required this.onSave,
    required this.locale,
    this.currencyCode,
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
    _nameController = TextEditingController(text: widget.item?.name);

    // Use a locale-aware decimal format for editing, not currency format.
    final numberFormat = intl.NumberFormat.decimalPattern(widget.locale);

    _paymentAmountController = TextEditingController(
      text: widget.item?.monthlyPayment != null
          ? numberFormat.format(widget.item!.monthlyPayment)
          : '',
    );

    _totalAmountController = TextEditingController(
      text: widget.item?.totalAmount != null
          ? numberFormat.format(widget.item!.totalAmount)
          : '',
    );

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

  /// **FIXED:** Add this robust parsing function to handle both '.' and ',' as decimal separators.
  double? _parseAmount(String? amount) {
    if (amount == null || amount.isEmpty) return null;
    // Standardize the number string by replacing locale-specific commas with periods.
    final sanitized = amount.replaceAll(',', '.');
    return double.tryParse(sanitized);
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text;

      // **FIXED:** Use the robust parser for both fields.
      final paymentAmount = _parseAmount(_paymentAmountController.text) ?? 0.0;
      final totalAmount = _parseAmount(_totalAmountController.text);

      final newItem = (widget.item ??
              ExpenseItem(name: '', icon: Icons.receipt, monthlyPayment: 0.0))
          .copyWith(
        name: name,
        monthlyPayment: paymentAmount,
        isPayoff: _isPayoff,
        // Ensure totalAmount is only set for payoff expenses
        totalAmount: _isPayoff ? totalAmount : null,
        paymentFrequency: _isPayoff ? _frequency : PaymentFrequency.monthly,
      );

      widget.onSave(newItem);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencySymbol = CurrencyHelper.getCurrencySymbol(
      widget.locale,
      widget.currencyCode,
    );
    return GlassDialog(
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
                validator: (v) =>
                    (v == null || v.isEmpty) ? l10n.errorEnterName : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _paymentAmountController,
                decoration: InputDecoration(
                  labelText: l10n.monthlyPayment,
                  prefixText: '$currencySymbol ',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*[,.]?\d*'))
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.errorEnterAmount;
                  // **FIXED:** Use the robust parser and correct error messages.
                  final n = _parseAmount(v);
                  if (n == null) return l10n.errorInvalidNumber;
                  if (n <= 0) return l10n.errorAmountPositive;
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
                transitionBuilder: (child, animation) =>
                    SizeTransition(sizeFactor: animation, child: child),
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
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*[,.]?\d*'))
                            ],
                            validator: (v) {
                              if (!_isPayoff) return null;
                              if (v == null || v.isEmpty) {
                                return l10n.errorEnterTotal;
                              }
                              // **FIXED:** Use the robust parser and correct error messages.
                              final n = _parseAmount(v);
                              if (n == null) return l10n.errorInvalidNumber;
                              if (n <= 0) return l10n.errorAmountPositive;
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                          Text(
                            l10n.frequency, // Use localization key
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 8),
                          SegmentedButton<PaymentFrequency>(
                            showSelectedIcon: false,
                            segments: <ButtonSegment<PaymentFrequency>>[
                              ButtonSegment(
                                value: PaymentFrequency.daily,
                                label: Text(l10n.daily),
                              ),
                              ButtonSegment(
                                value: PaymentFrequency.weekly,
                                label: Text(l10n.weekly),
                              ),
                              ButtonSegment(
                                value: PaymentFrequency.monthly,
                                label: Text(l10n.monthly),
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
                              visualDensity:
                                  VisualDensity(horizontal: -1, vertical: -1),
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
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel.toUpperCase())),
        ElevatedButton(
            onPressed: _submitForm, child: Text(l10n.save.toUpperCase())),
      ],
    );
  }
}
