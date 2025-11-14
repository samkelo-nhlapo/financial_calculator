import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';

class DeletedItem {
  final FinancialItem item;
  final Category category;
  final DateTime deletedAt;

  DeletedItem({
    required this.item,
    required this.category,
    required this.deletedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'item': item.toJson(),
      'category': category.name,
      'createdAt': item.createdAt.toIso8601String(),
      'deletedAt': deletedAt.toIso8601String(),
    };
  }

  factory DeletedItem.fromJson(Map<String, dynamic> json) {
    final category = Category.values.byName(json['category'] as String);
    late FinancialItem item;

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
      deletedAt: json['deletedAt'] != null
          ? DateTime.parse(json['deletedAt'] as String)
          : DateTime.now(),
    );
  }
}
