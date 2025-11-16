import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;

class AddItemDialog extends StatefulWidget {
  final String title;
  final Function(String name, double amount, IncomeFrequency frequency, DateTime? date) onSave;
  final String? initialName;
  final double? initialAmount;
  final IncomeFrequency? initialFrequency;
  final DateTime? initialDate;
  final String locale;

  const AddItemDialog({
    super.key,
    required this.title,
    required this.onSave,
    required this.locale,
    this.initialName,
    this.initialAmount,
    this.initialFrequency,
    this.initialDate,
  });

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final String _currencySymbol;

  // --- State variables to manage UI logic ---
  late bool _isRecurring;
  late IncomeFrequency _frequency;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _currencySymbol = CurrencyHelper.getCurrencySymbol(widget.locale);
    _nameController = TextEditingController(text: widget.initialName);
    _amountController = TextEditingController(
      text: widget.initialAmount != null
          ? intl.NumberFormat.currency(locale: widget.locale, symbol: '').format(widget.initialAmount)
          : '',
    );

    // Initialize state based on the provided item
    _isRecurring = widget.initialFrequency != null && widget.initialFrequency != IncomeFrequency.none;
    _frequency = widget.initialFrequency ?? IncomeFrequency.monthly; // Default to monthly if recurring
    _selectedDate = widget.initialDate;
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
      final amount = double.tryParse(_amountController.text.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;

      // Determine final frequency and date based on the switch
      final finalFrequency = _isRecurring ? _frequency : IncomeFrequency.none;
      final finalDate = _isRecurring ? _selectedDate : null;

      widget.onSave(name, amount, finalFrequency, finalDate);
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(), // Users shouldn't schedule reminders for the past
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
    final l10n = AppLocalizations.of(context)!;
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
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: l10n.amount,
                  prefixText: '$_currencySymbol ',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*[,.]?\d*'))],
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.errorEnterAmount;
                  final n = double.tryParse(v.replaceAll(RegExp(r'[^\d.]'), ''));
                  if (n == null) return l10n.errorInvalidNumber;
                  if (n <= 0) return l10n.errorAmountPositive;
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                title: Text(l10n.recurringIncome),
                value: _isRecurring,
                onChanged: (value) => setState(() => _isRecurring = value),
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => SizeTransition(sizeFactor: animation, child: child),
                child: _isRecurring
                    ? Column(
                  key: const ValueKey('recurring-fields'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    // --- Frequency Selector ---
                    Text(
                      l10n.frequency,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<IncomeFrequency>(
                      showSelectedIcon: false,
                      segments: <ButtonSegment<IncomeFrequency>>[
                        ButtonSegment(value: IncomeFrequency.weekly, label: Text(l10n.weekly)),
                        ButtonSegment(value: IncomeFrequency.monthly, label: Text(l10n.monthly)),
                      ],
                      selected: {_frequency},
                      onSelectionChanged: (newSelection) {
                        setState(() {
                          // Exclude 'none' and 'daily' which aren't options here
                          if (newSelection.first != IncomeFrequency.none && newSelection.first != IncomeFrequency.daily) {
                            _frequency = newSelection.first;
                          }
                        });
                      },
                      style: const ButtonStyle(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity(horizontal: -1, vertical: -1),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // --- Date Picker ---
                    Text(
                      l10n.firstIncomeDate,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12.0),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedDate == null
                                  ? l10n.selectDate
                                  : intl.DateFormat.yMMMd().format(_selectedDate!),
                            ),
                            const Icon(Icons.calendar_today, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
                    : const SizedBox.shrink(key: ValueKey('no-recurring')),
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
