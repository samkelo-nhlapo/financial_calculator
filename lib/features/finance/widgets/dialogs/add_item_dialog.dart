import 'package:financial_calculator/core/services/notification_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:provider/provider.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:financial_calculator/core/widgets/glass_dialog.dart';

class AddItemDialog extends StatefulWidget {
  final String title;
  final Function(
          String name, double amount, IncomeFrequency frequency, DateTime? date)
      onSave;
  final String locale;
  final String? currencyCode;

  // --- MODIFIED: Added item ID for notifications ---
  final String?
      itemId; // A unique ID for the income item (e.g., from a database)
  final String? initialName;
  final double? initialAmount;
  final IncomeFrequency? initialFrequency;
  final DateTime? initialDate;

  const AddItemDialog({
    super.key,
    required this.title,
    required this.onSave,
    required this.locale,
    this.currencyCode,
    this.itemId,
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

  // --- ADDED: Instance of NotificationService ---
  final NotificationService _notificationService = NotificationService();

  late bool _isRecurring;
  late IncomeFrequency _frequency;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _currencySymbol = CurrencyHelper.getCurrencySymbol(
      widget.locale,
      widget.currencyCode,
    );
    _nameController = TextEditingController(text: widget.initialName);

    // Use a specific number format to avoid adding currency symbols to the text field
    final numberFormat = intl.NumberFormat.decimalPattern(widget.locale);
    _amountController = TextEditingController(
      text: widget.initialAmount != null
          ? numberFormat.format(widget.initialAmount)
          : '',
    );

    _isRecurring = widget.initialFrequency != null &&
        widget.initialFrequency != IncomeFrequency.none;
    _frequency = widget.initialFrequency ?? IncomeFrequency.monthly;
    _selectedDate = widget.initialDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  /// **FIXED:** Robustly parses the amount string, handling both '.' and ',' as decimal separators.
  double? _parseAmount(String amount) {
    // Standardize the number string by replacing locale-specific commas with periods.
    final sanitized = amount.replaceAll(',', '.');
    return double.tryParse(sanitized);
  }

  /// **FIXED:** Integrated robust parsing and complete validation.
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_isRecurring && _selectedDate == null) {
      setState(() {});
      return;
    }

    final name = _nameController.text;
    final amount = _parseAmount(_amountController.text) ?? 0.0;
    final finalFrequency = _isRecurring ? _frequency : IncomeFrequency.none;
    final finalDate = _isRecurring ? _selectedDate : null;

    if (widget.itemId != null) {
      final notificationId = widget.itemId.hashCode;

      if (_isRecurring && finalDate != null) {
        final reminderDays = context
            .read<LocalStorageService>()
            .getRecurringIncomeReminderDays();
        final l10n = AppLocalizations.of(context)!;
        final notificationBody = reminderDays == 1
            ? l10n.notificationIncomeDueTomorrow(name)
            : l10n.notificationIncomeDueInDays(name, reminderDays);
        await _notificationService.scheduleIncomeReminder(
          notificationId,
          tz.TZDateTime.from(finalDate, tz.local),
          frequency: finalFrequency,
          reminderDays: reminderDays,
          notificationTitle: l10n.notificationUpcomingIncomeTitle,
          notificationBody: notificationBody,
        );
      } else {
        await _notificationService.cancelNotification(notificationId);
      }
    }

    widget.onSave(name, amount, finalFrequency, finalDate);
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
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
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: l10n.amount,
                  prefixText: '$_currencySymbol ',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                // Allow both comma and period for user-friendly input
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*[,.]?\d*'))
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.errorEnterAmount;
                  // Use the robust parser for validation
                  final n = _parseAmount(v);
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
                transitionBuilder: (child, animation) =>
                    SizeTransition(sizeFactor: animation, child: child),
                child: _isRecurring
                    ? Column(
                        key: const ValueKey('recurring-fields'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          Text(
                            l10n.frequency,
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
                          SegmentedButton<IncomeFrequency>(
                            showSelectedIcon: false,
                            segments: <ButtonSegment<IncomeFrequency>>[
                              ButtonSegment(
                                  value: IncomeFrequency.weekly,
                                  label: Text(l10n.weekly)),
                              ButtonSegment(
                                  value: IncomeFrequency.monthly,
                                  label: Text(l10n.monthly)),
                            ],
                            selected: {_frequency},
                            onSelectionChanged: (newSelection) {
                              setState(() {
                                if (newSelection.first !=
                                        IncomeFrequency.none &&
                                    newSelection.first !=
                                        IncomeFrequency.daily) {
                                  _frequency = newSelection.first;
                                }
                              });
                            },
                            style: const ButtonStyle(
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity:
                                  VisualDensity(horizontal: -1, vertical: -1),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            l10n.firstIncomeDate,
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
                          InkWell(
                            onTap: _pickDate,
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding:
                                    EdgeInsets.symmetric(horizontal: 12.0),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _selectedDate == null
                                        ? l10n.selectDate
                                        : intl.DateFormat.yMMMd()
                                            .format(_selectedDate!),
                                  ),
                                  const Icon(Icons.calendar_today,
                                      color: Colors.grey),
                                ],
                              ),
                            ),
                          ),
                          // --- Validation message for the date ---
                          if (_isRecurring && _selectedDate == null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                l10n.errorSelectDate,
                                style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                    fontSize: 12),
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
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel.toUpperCase())),
        ElevatedButton(
            onPressed: _submitForm, child: Text(l10n.save.toUpperCase())),
      ],
    );
  }
}
