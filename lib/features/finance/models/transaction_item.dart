import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';

class TransactionItem extends FinancialItem {

  TransactionItem({
    super.id,
    required super.name,
    required super.icon,
    required super.amount,
    super.createdAt,
  });

  @override
  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] as String?,
      name: json['name'] as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      icon: IconData(json['icon'] as int, fontFamily: 'MaterialIcons'),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'name': name,
      'amount': amount,
      'icon': icon.codePoint,
    };
  }
}
