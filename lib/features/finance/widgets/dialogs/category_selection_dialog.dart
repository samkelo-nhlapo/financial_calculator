import 'package:flutter/material.dart';
import '../../models/category.dart';

class CategorySelectionDialog extends StatelessWidget {
  const CategorySelectionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Item'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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

  Widget _buildCategoryOption(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Category category,
        required Color color,
      }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      onTap: () {
        Navigator.of(context).pop(category);
      },
      splashColor: color.withValues(alpha: 0.1),
    );
  }
}
