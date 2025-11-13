import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart'; // Add this import for Cupertino widgets
import 'package:intl/intl.dart';
import '../../models/saving_item.dart';

// A specific callback that returns a fully-formed SavingItem.
typedef OnSaveSaving = void Function(SavingItem item);

/// A dialog specifically for adding or editing a [SavingItem].
///
/// It includes fields for goal-based savings, such as a total goal amount
/// and an optional target date.
class AddSavingDialog extends StatefulWidget {
  final String title;
  final OnSaveSaving onSave;

  /// An optional existing [SavingItem] to pre-fill the fields for editing.
  final SavingItem? item;

  const AddSavingDialog({
    super.key,
    required this.title,
    required this.onSave,
    this.item,
  });

  @override
  State<AddSavingDialog> createState() => _AddSavingDialogState();
}

class _AddSavingDialogState extends State<AddSavingDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _contributionController;
  late final TextEditingController _totalAmountController;

  late SavingType _savingType;
  DateTime? _targetDate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name);
    _contributionController =
        TextEditingController(text: widget.item?.monthlyContribution.toString());
    _totalAmountController =
        TextEditingController(text: widget.item?.totalAmount.toString());

    _savingType = widget.item?.type ?? SavingType.general;
    _targetDate = widget.item?.targetDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contributionController.dispose();
    _totalAmountController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text;
      final contribution =
          double.tryParse(_contributionController.text) ?? 0.0;
      final totalAmount = double.tryParse(_totalAmountController.text);

      final newItem = (widget.item ??
          SavingItem(
              name: '', icon: Icons.savings, monthlyContribution: 0.0))
          .copyWith(
        name: name,
        monthlyContribution: contribution,
        type: _savingType,
        totalAmount: _savingType == SavingType.goalBased ? totalAmount : 0.0,
        targetDate: _savingType == SavingType.goalBased ? _targetDate : null,
      );

      widget.onSave(newItem);
      Navigator.of(context).pop();
    }
  }

  // --- NEW: iOS-style Date Picker ---
  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initialDate = _targetDate != null && !_targetDate!.isBefore(today)
        ? _targetDate!
        : today;

    // Show the iOS-style date picker
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => Container(
        height: 216, // Standard height for iOS pickers
        padding: const EdgeInsets.only(top: 6.0),
        // Use iOS system background color
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Header with Done button
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: CupertinoColors.systemBackground.resolveFrom(context),
                  border: Border(
                    bottom: BorderSide(
                      color: CupertinoColors.separator.resolveFrom(context),
                      width: 0.0,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    CupertinoButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Date Picker
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: initialDate,
                  minimumDate: today,
                  maximumDate: DateTime(2101),
                  onDateTimeChanged: (DateTime newDate) {
                    setState(() {
                      _targetDate = newDate;
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  // --- END OF iOS Date Picker ---

  @override
  Widget build(BuildContext context) {
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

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
                decoration: const InputDecoration(labelText: 'Saving Name'),
                validator: (v) =>
                (v == null || v.isEmpty) ? 'Please enter a name.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contributionController,
                decoration:
                const InputDecoration(labelText: 'Monthly Contribution'),
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Please enter an amount.';
                  }
                  final n = double.tryParse(v);
                  if (n == null) return 'Please enter a valid number.';
                  if (n <= 0) return 'Amount must be positive.';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Saving Type',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<SavingType>(
                showSelectedIcon: false,
                segments: const <ButtonSegment<SavingType>>[
                  ButtonSegment(
                    value: SavingType.general,
                    label: Text('General'),
                  ),
                  ButtonSegment(
                    value: SavingType.goalBased,
                    label: Text('Goal-Based'),
                  ),
                ],
                selected: {_savingType},
                onSelectionChanged: (newSelection) {
                  setState(() {
                    _savingType = newSelection.first;
                  });
                },
                style: const ButtonStyle(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity(horizontal: -1, vertical: -1),
                  alignment: Alignment.center,
                ),
              ),
              const SizedBox(height: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) =>
                    SizeTransition(sizeFactor: animation, child: child),
                child: _savingType == SavingType.goalBased
                    ? Column(
                  key: const ValueKey('goal-fields'),
                  children: [
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _totalAmountController,
                      decoration:
                      const InputDecoration(labelText: 'Goal Amount'),
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      validator: (v) {
                        if (_savingType != SavingType.goalBased) {
                          return null;
                        }
                        if (v == null || v.isEmpty) {
                          return 'Please enter the goal amount.';
                        }
                        final n = double.tryParse(v);
                        if (n == null) {
                          return 'Please enter a valid number.';
                        }
                        if (n <= 0) return 'Amount must be positive.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Target Date (Optional)'),
                      subtitle: Text(_targetDate == null
                          ? 'Not set'
                          : DateFormat.yMMMd().format(_targetDate!)),
                      trailing: Icon(
                        isIOS ? CupertinoIcons.calendar : Icons.calendar_today,
                      ),
                      onTap: () => _selectDate(context),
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
            child: const Text('CANCEL')),
        ElevatedButton(onPressed: _submitForm, child: const Text('SAVE')),
      ],
    );
  }
}