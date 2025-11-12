import 'package:flutter/material.dart';

/// A reusable dialog for adding or editing a financial item with a name and an amount.
///
/// This dialog contains a form with two fields: one for the item's name and
/// another for its amount. It performs validation to ensure that both fields
/// are filled and that the amount is a positive number.
class AddItemDialog extends StatefulWidget {
  /// The title displayed at the top of the dialog.
  final String title;

  /// The callback function that is executed when the user saves the item.
  /// It returns the entered name and amount.
  final Function(String name, double amount) onSave;

  // --- FIX: Add optional parameters to hold existing data for editing ---
  /// The initial name to display in the name field, used for editing.
  final String? initialName;

  /// The initial amount to display in the amount field, used for editing.
  final double? initialAmount;

  /// Creates an [AddItemDialog].
  const AddItemDialog({
    super.key,
    required this.title,
    required this.onSave,
    // Add the new parameters to the constructor.
    this.initialName,
    this.initialAmount,
  });

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog> {
  final _formKey = GlobalKey<FormState>();
  // Controllers are now initialized in initState.
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    // --- FIX: Pre-fill the controllers with initial data if it exists ---
    _nameController = TextEditingController(text: widget.initialName);
    _amountController = TextEditingController(text: widget.initialAmount?.toString());
  }

  @override
  void dispose() {
    // Dispose controllers to free up resources when the widget is removed from the widget tree.
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  /// Validates the form and calls the onSave callback if the input is valid.
  void _submitForm() {
    // `currentState!.validate()` triggers the validator functions on the TextFormFields.
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text;
      final amount = double.tryParse(_amountController.text) ?? 0.0;

      // Pass the data back to the parent widget.
      widget.onSave(name, amount);

      // Close the dialog upon successful save.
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
          // Ensures the column only takes up the minimum vertical space needed.
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              // Validator for the name field.
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name.';
                }
                return null; // Return null if the input is valid.
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              // Validator for the amount field.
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
                return null; // Return null if the input is valid.
              },
            ),
          ],
        ),
      ),
      actions: [
        // A button to close the dialog without saving.
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCEL'),
        ),
        // A button to submit the form and save the data.
        ElevatedButton(
          onPressed: _submitForm,
          child: const Text('SAVE'),
        ),
      ],
    );
  }
}
