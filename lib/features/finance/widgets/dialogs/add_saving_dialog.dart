import 'package:flutter/material.dart';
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
    // Pre-fill controllers and state from the existing item, if provided.
    _nameController = TextEditingController(text: widget.item?.name);
    _contributionController = TextEditingController(text: widget.item?.monthlyContribution.toString());
    _totalAmountController = TextEditingController(text: widget.item?.totalAmount.toString());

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
      final contribution = double.tryParse(_contributionController.text) ?? 0.0;
      final totalAmount = double.tryParse(_totalAmountController.text);

      // Create a new SavingItem. If editing, use copyWith to preserve id and createdAt.
      final newItem = (widget.item ?? SavingItem(name: '', icon: Icons.savings, monthlyContribution: 0.0)).copyWith(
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _targetDate) {
      setState(() {
        _targetDate = picked;
      });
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
                decoration: const InputDecoration(labelText: 'Saving Name'),
                validator: (v) => (v == null || v.isEmpty) ? 'Please enter a name.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contributionController,
                decoration: const InputDecoration(labelText: 'Monthly Contribution'),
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
              DropdownButtonFormField<SavingType>(
                initialValue: _savingType,
                decoration: const InputDecoration(labelText: 'Saving Type'),
                items: SavingType.values
                    .map((t) => DropdownMenuItem(
                  value: t,
                  child: Text(t == SavingType.goalBased ? 'Goal-Based' : 'General'),
                ))
                    .toList(),
                onChanged: (value) => setState(() => _savingType = value ?? SavingType.general),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => SizeTransition(sizeFactor: animation, child: child),
                child: _savingType == SavingType.goalBased
                    ? Column(
                  key: const ValueKey('goal-fields'),
                  children: [
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _totalAmountController,
                      decoration: const InputDecoration(labelText: 'Goal Amount'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (_savingType != SavingType.goalBased) return null;
                        if (v == null || v.isEmpty) return 'Please enter the goal amount.';
                        final n = double.tryParse(v);
                        if (n == null) return 'Please enter a valid number.';
                        if (n <= 0) return 'Amount must be positive.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Target Date (Optional)'),
                      subtitle: Text(_targetDate == null ? 'Not set' : DateFormat.yMMMd().format(_targetDate!)),
                      trailing: const Icon(Icons.calendar_today),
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
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('CANCEL')),
        ElevatedButton(onPressed: _submitForm, child: const Text('SAVE')),
      ],
    );
  }
}

