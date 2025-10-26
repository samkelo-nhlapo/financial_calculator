import 'package:flutter/material.dart';
import '../../models/category.dart';/// A dialog that allows the user to select a financial category.
///
/// This dialog presents options for Income, Expense, and Saving. When an option
/// is tapped, the dialog is closed and the corresponding [Category] enum is
/// returned via `Navigator.pop`.
class CategorySelectionDialog extends StatelessWidget {
  /// Creates a new [CategorySelectionDialog].
  const CategorySelectionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // The title of the dialog.
      title: const Text('Add New Item'),
      // The content of the dialog, containing the list of categories.
      content: Column(
        mainAxisSize: MainAxisSize.min, // Make the column size itself to its children.
        children: [
          // Each category is represented by a helper widget for clean code.
          _buildCategoryOption(
            context,
            title: 'Income',
            icon: Icons.attach_money,
            category: Category.income,
            color: Colors.green,
          ),
          _buildCategoryOption(
            context,
            title: 'Expense',
            icon: Icons.receipt_long,
            category: Category.expense,
            color: Colors.red,
          ),
          _buildCategoryOption(
            context,
            title: 'Saving',
            icon: Icons.savings,
            category: Category.saving,
            color: Colors.blue,
          ),
        ],
      ),
    );
  }

  /// A private helper method to build a tappable row for each category.
  ///
  /// This avoids code duplication and keeps the `build` method clean.
  Widget _buildCategoryOption(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Category category,
        required Color color,
      }) {
    return ListTile(
      leading: Icon(icon, color: color), // Use a distinct color for each category.
      title: Text(title),
      onTap: () {
        // When the user taps this option, close the dialog and
        // return the selected category as the result.
        Navigator.of(context).pop(category);
      },
      // Add a subtle visual feedback on tap.
      splashColor: color.withOpacity(0.1),
    );
  }
}
