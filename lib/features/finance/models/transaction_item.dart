import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';

/// Represents a simple transaction, typically used for income.
/// It extends [FinancialItem] to inherit common properties like name, icon, and amount.
class TransactionItem extends FinancialItem {
  // The 'amount' property is now inherited from the FinancialItem base class.

  // The constructor passes the 'amount' to the parent 'FinancialItem' class
  // using the `super` keyword, satisfying the base class requirements.
  const TransactionItem({
    required super.name,
    required super.icon,
    required super.amount, // This correctly calls the parent constructor.
  });

  /// Creates a [TransactionItem] from a JSON map.
  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      name: json['name'] as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      icon: IconData(json['icon'] as int, fontFamily: 'MaterialIcons'),
    );
  }

  /// Converts the [TransactionItem] to a JSON map for storage.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'amount': amount, // The inherited 'amount' is used for serialization.
      'icon': icon.codePoint,
    };
  }
}
