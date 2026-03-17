import 'package:flutter/material.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import '../../models/expense_item.dart';
import 'package:financial_calculator/core/utils/amount_input.dart';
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
  late ExpenseCategory _category;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name);

    _paymentAmountController = TextEditingController(
      text: AmountInput.formatEditing(
        widget.item?.monthlyPayment,
        widget.locale,
      ),
    );

    _totalAmountController = TextEditingController(
      text: AmountInput.formatEditing(widget.item?.totalAmount, widget.locale),
    );

    _isPayoff = widget.item?.isPayoff ?? false;
    _frequency = widget.item?.paymentFrequency ?? PaymentFrequency.monthly;
    _category = widget.item?.category ??
        _categoryForIcon(widget.item?.icon) ??
        ExpenseCategory.general;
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
    return AmountInput.parse(amount);
  }

  ExpenseCategory? _categoryForIcon(IconData? icon) {
    if (icon == null) return null;
    for (final category in ExpenseCategory.values) {
      if (category.icon.codePoint == icon.codePoint) {
        return category;
      }
    }
    return null;
  }

  String _categoryLabel(AppLocalizations l10n, ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.general:
        return l10n.expenseCategoryGeneral;
      case ExpenseCategory.housing:
        return l10n.expenseCategoryHousing;
      case ExpenseCategory.utilities:
        return l10n.expenseCategoryUtilities;
      case ExpenseCategory.internet:
        return l10n.expenseCategoryInternet;
      case ExpenseCategory.groceries:
        return l10n.expenseCategoryGroceries;
      case ExpenseCategory.transport:
        return l10n.expenseCategoryTransport;
      case ExpenseCategory.health:
        return l10n.expenseCategoryHealth;
      case ExpenseCategory.insurance:
        return l10n.expenseCategoryInsurance;
      case ExpenseCategory.debt:
        return l10n.expenseCategoryDebt;
      case ExpenseCategory.education:
        return l10n.expenseCategoryEducation;
      case ExpenseCategory.entertainment:
        return l10n.expenseCategoryEntertainment;
      case ExpenseCategory.subscriptions:
        return l10n.expenseCategorySubscriptions;
    }
  }

  String _paymentLabel(AppLocalizations l10n) {
    if (!_isPayoff || _frequency == PaymentFrequency.monthly) {
      return l10n.monthlyPayment;
    }
    final frequencyLabel = _frequency == PaymentFrequency.daily
        ? l10n.daily
        : l10n.weekly;
    return '${l10n.amount} ($frequencyLabel)';
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text;

      // **FIXED:** Use the robust parser for both fields.
      final paymentAmount = _parseAmount(_paymentAmountController.text) ?? 0.0;
      final totalAmount = _parseAmount(_totalAmountController.text);

      final newItem = (widget.item ??
              ExpenseItem(
                name: '',
                monthlyPayment: 0.0,
                category: _category,
              ))
          .copyWith(
        name: name,
        monthlyPayment: paymentAmount,
        isPayoff: _isPayoff,
        // Ensure totalAmount is only set for payoff expenses
        totalAmount: _isPayoff ? (totalAmount ?? 0.0) : 0.0,
        paymentFrequency: _isPayoff ? _frequency : PaymentFrequency.monthly,
        category: _category,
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
              DropdownButtonFormField<ExpenseCategory>(
                initialValue: _category,
                decoration: InputDecoration(
                  labelText: l10n.expenseCategory,
                ),
                items: ExpenseCategory.values
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Row(
                          children: [
                            Icon(
                              category.icon,
                              size: 18,
                              color: category.color,
                            ),
                            const SizedBox(width: 8),
                            Text(_categoryLabel(l10n, category)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _category = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _paymentAmountController,
                decoration: InputDecoration(
                  labelText: _paymentLabel(l10n),
                  prefixText: '$currencySymbol ',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: AmountInput.formatters(),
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
                            inputFormatters: AmountInput.formatters(),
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
