import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';

enum IncomeFrequency {  none,
  daily,
  weekly,
  monthly,
}

class TransactionItem extends FinancialItem {
  final IncomeFrequency frequency;
  final DateTime? incomeDate;

  TransactionItem({
    super.id,
    required super.name,
    required super.icon,
    required super.amount,
    super.createdAt,
    this.frequency = IncomeFrequency.none,
    this.incomeDate,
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
      frequency: IncomeFrequency.values.firstWhere(
            (e) => e.name == json['frequency'],
        orElse: () => IncomeFrequency.none,
      ),
      // --- FIX 1: Deserialize the incomeDate ---
      incomeDate: json['incomeDate'] != null
          ? DateTime.parse(json['incomeDate'] as String)
          : null,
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
      'frequency': frequency.name,
      // --- FIX 2: Serialize the incomeDate ---
      'incomeDate': incomeDate?.toIso8601String(),
    };
  }
}
