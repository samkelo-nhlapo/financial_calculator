// lib/features/finance/models/deleted_item.dart

import 'category.dart';

/// Represents an item that has been deleted, preserving its data and category for undo functionality.
class DeletedItem {
  /// The deleted item itself, which can be a [TransactionItem], [ExpenseItem], or [SavingItem].
  final Object item;

  /// The category of the deleted item.
  final Category category;

  /// Creates a new [DeletedItem].
  DeletedItem({
    required this.item,
    required this.category,
  });
}
