import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';

/// Represents an item that has been deleted, capturing the item itself,
/// its category, and the timestamps for creation and deletion.
///
/// By using a generic type `T`, we ensure the `item` is always a `FinancialItem`,
/// eliminating the need for casting elsewhere in the code.
class DeletedItem {
  // --- FIX: The item is now guaranteed to be a FinancialItem ---
  final FinancialItem item;
  final Category category;
  final DateTime deletedAt;

  // The constructor no longer needs a separate 'createdAt' because
  // it's already a property of the 'item' itself.
  DeletedItem({
    required this.item,
    required this.category,
    required this.deletedAt,
  });

  /// Converts the [DeletedItem] instance to a JSON map for persistent storage.
  Map<String, dynamic> toJson() {
    return {
      // The item already knows how to serialize itself via its own toJson method.
      'item': item.toJson(),
      'category': category.name,
      // We get createdAt directly from the item, ensuring it's the original timestamp.
      'createdAt': item.createdAt.toIso8601String(),
      'deletedAt': deletedAt.toIso8601String(),
    };
  }

  /// Creates a [DeletedItem] instance from a JSON map.
  /// This factory correctly reconstructs the specific financial item based on the category.
  factory DeletedItem.fromJson(Map<String, dynamic> json) {
    final category = Category.values.byName(json['category'] as String);
    late FinancialItem item;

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
      // `deletedAt` might be null in older data, so we provide a fallback.
      deletedAt: json['deletedAt'] != null
          ? DateTime.parse(json['deletedAt'] as String)
          : DateTime.now(),
    );
  }
}
