// lib/features/finance/models/transaction_item.dart
import 'package:flutter/material.dart';

/// Represents a simple financial transaction, typically used for income.
class TransactionItem {
  /// The name of the transaction.
  String name;

  /// The amount of the transaction.
  double amount;

  /// The icon representing the transaction.
  IconData icon;

  /// Creates a new [TransactionItem].
  TransactionItem({required this.name, required this.amount, required this.icon});

  /// Creates a [TransactionItem] from a JSON map.
  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      name: json['name'],
      amount: json['amount'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
    );
  }

  /// Converts the [TransactionItem] to a JSON map.
  Map<String, dynamic> toJson() {
    return {'name': name, 'amount': amount, 'icon': icon.codePoint};
  }
}
