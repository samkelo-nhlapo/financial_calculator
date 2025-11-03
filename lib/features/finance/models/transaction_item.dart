import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';

/// Represents a simple transaction, typically used for income.
/// It extends [FinancialItem] to inherit common properties.
class TransactionItem extends FinancialItem {

  // SOLUTION: Update the constructor to accept and pass all required
  // fields to the 'super' (FinancialItem) constructor.
  TransactionItem({
    super.id, // Optional: for reconstructing from JSON
    required super.name,
    required super.icon,
    required super.amount,
    super.createdAt, // Optional: for reconstructing from JSON
  });

  /// Creates a [TransactionItem] from a JSON map.
  @override
  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      // Pass the decoded values to the constructor.
      id: json['id'] as String?,
      name: json['name'] as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      icon: IconData(json['icon'] as int, fontFamily: 'MaterialIcons'),
      // Decode the createdAt date from the JSON string.
      // Provide a fallback for any old data that might not have this field.
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  /// Converts the [TransactionItem] to a JSON map for storage.
  @override
  Map<String, dynamic> toJson() {
    return {
      // Include the new fields in the JSON output.
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'name': name,
      'amount': amount,
      'icon': icon.codePoint,
    };
  }
}
