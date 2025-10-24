// lib/features/finance/models/expense_item.dart
import 'package:flutter/material.dart';

/// Represents an expense item, which can be a recurring cost or a debt to be paid off.
class ExpenseItem {
  /// The name of the expense.
  String name;

  /// The total amount of the expense, used for payoff calculations. Defaults to 0.
  double totalAmount;

  /// The monthly payment for the expense.
  double monthlyPayment;

  /// The icon representing the expense.
  IconData icon;

  /// A flag indicating if this is a payoff expense. Defaults to false.
  bool isPayoff;

  /// Creates a new [ExpenseItem].
  ExpenseItem({
    required this.name,
    required this.monthlyPayment,
    required this.icon,
    this.totalAmount = 0,
    this.isPayoff = false,
  });

  /// Calculates the number of months to pay off the expense if it's a payoff expense.
  ///
  /// Returns `null` if it's not a payoff expense or the monthly payment is zero or negative.
  int? get monthsToPayOff {
    if (!isPayoff || monthlyPayment <= 0) return null;
    return (totalAmount / monthlyPayment).ceil();
  }

  /// Creates an [ExpenseItem] from a JSON map.
  factory ExpenseItem.fromJson(Map<String, dynamic> json) {
    return ExpenseItem(
      name: json['name'],
      monthlyPayment: json['monthlyPayment'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
      totalAmount: json['totalAmount'],
      isPayoff: json['isPayoff'],
    );
  }

  /// Converts the [ExpenseItem] to a JSON map.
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
