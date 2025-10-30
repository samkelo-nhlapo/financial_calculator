import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';

/// Represents an item that has been deleted, capturing the item itself,
/// its category, and the timestamps for creation and deletion.
class DeletedItem {
  final Object item;
  final Category category;
  final DateTime createdAt;
  final DateTime deletedAt;

  DeletedItem({
    required this.item,
    required this.category,
    required this.createdAt,
    required this.deletedAt,
  });

  /// Converts the [DeletedItem] instance to a JSON map for persistent storage.
  Map<String, dynamic> toJson() {
    dynamic itemJson;
    // Serialize the item based on its actual type
    if (item is TransactionItem) {
      itemJson = (item as TransactionItem).toJson();
    } else if (item is ExpenseItem) {
      itemJson = (item as ExpenseItem).toJson();
    } else if (item is SavingItem) {
      itemJson = (item as SavingItem).toJson();
    }

    return {
      'item': itemJson,
      'category': category.name,
      'createdAt': createdAt.toIso8601String(),
      'deletedAt': deletedAt.toIso8601String(),
    };
  }

  /// Creates a [DeletedItem] instance from a JSON map.
  /// This factory correctly reconstructs the specific financial item based on the category.
  factory DeletedItem.fromJson(Map<String, dynamic> json) {
    final category = Category.values.byName(json['category'] as String);
    Object item;

    // Reconstruct the correct item type from the nested JSON
    switch (category) {
      case Category.income:
        item = TransactionItem.fromJson(json['item'] as Map<String, dynamic>);
        break;
      case Category.expense:
        item = ExpenseItem.fromJson(json['item'] as Map<String, dynamic>);
        break;
      case Category.saving:
        item = SavingItem.fromJson(json['item'] as Map<String, dynamic>);
        break;
    }

    return DeletedItem(
      item: item,
      category: category,
      createdAt: DateTime.parse(json['createdAt'] as String),
      deletedAt: DateTime.parse(json['deletedAt'] as String),
    );
  }
}
