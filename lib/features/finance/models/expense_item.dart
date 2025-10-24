// lib/features/finance/models/expense_item.dart
import 'package:flutter/material.dart';

class ExpenseItem {
  String name;
  double totalAmount;
  double monthlyPayment;
  IconData icon;bool isPayoff;

  ExpenseItem({
    required this.name,
    required this.monthlyPayment,
    required this.icon,
    this.totalAmount = 0,
    this.isPayoff = false,
  });

  int? get monthsToPayOff {
    if (!isPayoff || monthlyPayment <= 0) return null;
    return (totalAmount / monthlyPayment).ceil();
  }

  factory ExpenseItem.fromJson(Map<String, dynamic> json) {
    return ExpenseItem(
      name: json['name'],
      monthlyPayment: json['monthlyPayment'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
      totalAmount: json['totalAmount'],
      isPayoff: json['isPayoff'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'monthlyPayment': monthlyPayment,
      'icon': icon.codePoint,
      'totalAmount': totalAmount,
      'isPayoff': isPayoff,
    };
  }
}
