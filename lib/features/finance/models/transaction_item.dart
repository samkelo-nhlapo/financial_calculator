// lib/features/finance/models/transaction_item.dart
import 'package:flutter/material.dart';

class TransactionItem {
  String name;
  double amount;
  IconData icon;
  TransactionItem({required this.name, required this.amount, required this.icon});

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      name: json['name'],
      amount: json['amount'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'amount': amount, 'icon': icon.codePoint};
  }
}
