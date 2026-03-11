import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:financial_calculator/l10n/app_localizations.dart';
import '../../models/saving_item.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/core/widgets/glass_dialog.dart';

typedef OnSaveSaving = void Function(SavingItem item);

class AddSavingDialog extends StatefulWidget {
  final String title;
  final OnSaveSaving onSave;
  final SavingItem? item;
  final String locale;
  final String? currencyCode;

  const AddSavingDialog({
    super.key,
    required this.title,
    required this.onSave,
    required this.locale,
    this.currencyCode,
    this.item,
  });

  @override
  State<AddSavingDialog> createState() => _AddSavingDialogState();
}

class _AddSavingDialogState extends State<AddSavingDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _contributionController;
  late final TextEditingController _goalAmountController;

  late SavingType _savingType;
  DateTime? _targetDate;

  // --- State for dynamic calculations ---
  int? _monthsToGoal;
  double? _requiredContributionValue;
  double? _calculatedContributionValue;
  double? _calculatedGoalValue;

  late final String _currencySymbol;

  @override
  void initState() {
    super.initState();
    _currencySymbol = CurrencyHelper.getCurrencySymbol(
      widget.locale,
      widget.currencyCode,
    );

    _nameController = TextEditingController(text: widget.item?.name);

    final editFormat = intl.NumberFormat.decimalPattern(widget.locale);

    _contributionController = TextEditingController(
      text: widget.item?.monthlyContribution != null
          ? editFormat.format(widget.item!.monthlyContribution)
          : '',
    );
    _goalAmountController = TextEditingController(
      text: widget.item?.totalAmount != null
          ? editFormat.format(widget.item!.totalAmount)
          : '',
    );

    _savingType = widget.item?.type ?? SavingType.general;
    _targetDate = widget.item?.targetDate;

    // Add listeners to trigger calculations
    _contributionController.addListener(_calculateGoal);
    _goalAmountController.addListener(_calculateGoal);

    // Initial calculation on load
    _calculateGoal();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contributionController.removeListener(_calculateGoal);
    _contributionController.dispose();
    _goalAmountController.removeListener(_calculateGoal);
    _goalAmountController.dispose();
    super.dispose();
  }

  double? _parseAmount(String? amount) {
    if (amount == null || amount.isEmpty) return null;
    final sanitized = amount.replaceAll(',', '.');
    return double.tryParse(sanitized);
  }

  /// **UPDATED:** Now calculates the goal amount as well.
  void _calculateGoal() {
    if (_savingType != SavingType.goalBased) {
      setState(() {
        _monthsToGoal = null;
        _requiredContributionValue = null;
        _calculatedContributionValue = null;
        _calculatedGoalValue = null;
      });
      return;
    }

    final goalAmount = _parseAmount(_goalAmountController.text);
    final contribution = _parseAmount(_contributionController.text);

    // --- Reset calculated values ---
    int? newMonthsToGoal;
    double? newRequiredContributionValue;
    double? newCalculatedContributionValue;
    double? newCalculatedGoalValue;

    // --- Perform Calculations ---
    if (goalAmount != null && goalAmount > 0) {
      // 1. Calculate months from goal and contribution
      if (contribution != null && contribution > 0) {
        final months = (goalAmount / contribution).ceil();
        newMonthsToGoal = months;
      }

      // 2. Calculate required contribution from goal and date
      if (_targetDate != null) {
        final monthsBetween = _getMonthsUntil(_targetDate!);
        if (monthsBetween >= 1) {
          final required = goalAmount / monthsBetween;
          newCalculatedContributionValue = required;
          newRequiredContributionValue = required;
        }
      }
    } else if (contribution != null &&
        contribution > 0 &&
        _targetDate != null) {
      // 3. **NEW**: Calculate the goal amount from contribution and date
      final monthsBetween = _getMonthsUntil(_targetDate!);
      if (monthsBetween >= 1) {
        final calculatedGoal = contribution * monthsBetween;
        newCalculatedGoalValue = calculatedGoal;
      }
    }

    // --- Update State ---
    if (newMonthsToGoal != _monthsToGoal ||
        newRequiredContributionValue != _requiredContributionValue ||
        newCalculatedGoalValue != _calculatedGoalValue) {
      setState(() {
        _monthsToGoal = newMonthsToGoal;
        _requiredContributionValue = newRequiredContributionValue;
        _calculatedContributionValue = newCalculatedContributionValue;
        _calculatedGoalValue = newCalculatedGoalValue;
      });
    }
  }

  int _getMonthsUntil(DateTime target) {
    final now = DateTime.now();
    return (target.year - now.year) * 12 + target.month - now.month;
  }

  /// **UPDATED:** Final version with intelligent save for all fields.
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text;

      // --- INTELLIGENT SAVING LOGIC ---
      final enteredContribution = _parseAmount(_contributionController.text);
      final enteredGoal = _parseAmount(_goalAmountController.text);

      double finalContribution;
      double? finalGoalAmount;

      if (enteredContribution != null && enteredContribution > 0) {
        finalContribution = enteredContribution;
      } else if (_savingType == SavingType.goalBased &&
          _calculatedContributionValue != null) {
        finalContribution = _calculatedContributionValue!;
      } else {
        finalContribution = 0.0;
      }

      if (_savingType == SavingType.goalBased) {
        if (enteredGoal != null && enteredGoal > 0) {
          finalGoalAmount = enteredGoal;
        } else if (_calculatedGoalValue != null) {
          finalGoalAmount = _calculatedGoalValue!;
        } else {
          finalGoalAmount = null;
        }
      } else {
        finalGoalAmount = null;
      }
      // --- END OF LOGIC ---

      final newItem = (widget.item ??
              SavingItem(
                  name: '', icon: Icons.savings, monthlyContribution: 0.0))
          .copyWith(
        name: name,
        monthlyContribution: finalContribution,
        type: _savingType,
        totalAmount: finalGoalAmount,
        targetDate: _savingType == SavingType.goalBased ? _targetDate : null,
      );

      widget.onSave(newItem);
      Navigator.of(context).pop();
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initialDate = _targetDate != null && !_targetDate!.isBefore(today)
        ? _targetDate!
        : DateTime(today.year, today.month + 1, today.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: DateTime(2101),
    );

    if (picked != null && picked != _targetDate) {
      setState(() {
        _targetDate = picked;
        _calculateGoal();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String formatAmount(double amount) {
      return CurrencyHelper.formatAmount(
        amount,
        widget.locale,
        widget.currencyCode,
      );
    }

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
                controller: _contributionController,
                decoration: InputDecoration(
                  labelText: l10n.monthlyContribution,
                  prefixText: _currencySymbol,
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*[,.]?\d*'))
                ],
                validator: (v) {
                  if (_savingType == SavingType.goalBased &&
                      _calculatedContributionValue != null &&
                      (v == null || v.isEmpty)) {
                    return null;
                  }
                  if (v == null || v.isEmpty) {
                    return l10n.errorEnterContribution;
                  }
                  final n = _parseAmount(v);
                  if (n == null) return l10n.errorInvalidNumber;
                  if (n <= 0) return l10n.errorContributionPositive;
                  return null;
                },
              ),
              if (_monthsToGoal != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    l10n.monthsToGoal(_monthsToGoal!),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                l10n.savingType,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<SavingType>(
                showSelectedIcon: false,
                segments: <ButtonSegment<SavingType>>[
                  ButtonSegment(
                    value: SavingType.general,
                    label: Text(l10n.general),
                  ),
                  ButtonSegment(
                    value: SavingType.goalBased,
                    label: Text(l10n.goalBased),
                  ),
                ],
                selected: {_savingType},
                onSelectionChanged: (newSelection) {
                  setState(() {
                    _savingType = newSelection.first;
                    _calculateGoal();
                  });
                },
              ),
              const SizedBox(height: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) =>
                    SizeTransition(sizeFactor: animation, child: child),
                child: _savingType == SavingType.goalBased
                    ? Column(
                        key: const ValueKey('goal-fields'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _goalAmountController,
                            decoration: InputDecoration(
                              labelText: l10n.savingGoalAmount,
                              prefixText: _currencySymbol,
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*[,.]?\d*'))
                            ],
                            // --- **THE FIX IS HERE** ---
                            validator: (v) {
                              // Goal amount is NOT required if it can be calculated from the other two fields.
                              final hasContribution =
                                  (_parseAmount(_contributionController.text) ??
                                          0) >
                                      0;
                              if (_savingType == SavingType.goalBased &&
                                  hasContribution &&
                                  _targetDate != null &&
                                  (v == null || v.isEmpty)) {
                                return null;
                              }
                              // Otherwise, standard validation applies.
                              if (_savingType != SavingType.goalBased) {
                                return null;
                              }
                              if (v == null || v.isEmpty) {
                                return l10n.errorEnterGoal;
                              }
                              final n = _parseAmount(v);
                              if (n == null) return l10n.errorInvalidNumber;
                              if (n <= 0) return l10n.errorGoalPositive;
                              return null;
                            },
                          ),
                          // Display the calculated goal amount if applicable
                          if (_calculatedGoalValue != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                l10n.goalWillBe(
                                  formatAmount(_calculatedGoalValue!),
                                ),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary),
                              ),
                            ),
                          const SizedBox(height: 16),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.period),
                            subtitle: Text(
                              _targetDate == null
                                  ? l10n.notSet
                                  : intl.DateFormat.yMMMd()
                                      .format(_targetDate!),
                            ),
                            trailing: const Icon(Icons.calendar_today),
                            onTap: () => _selectDate(context),
                          ),
                          if (_requiredContributionValue != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                l10n.requiredPerMonth(
                                  formatAmount(_requiredContributionValue!),
                                ),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary),
                              ),
                            ),
                        ],
                      )
                    : const SizedBox.shrink(key: ValueKey('no-goal')),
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
