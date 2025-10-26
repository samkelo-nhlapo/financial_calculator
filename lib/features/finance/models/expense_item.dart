// lib/features/finance/models/expense_item.dart
import 'package:flutter/material.dart';

/// Represents an expense item, which can be a recurring cost or a debt to be paid off.
class ExpenseItem {
  /// The name of the expense.  // FIX: Made the property 'final'.
  final String name;

  /// The total amount of the expense, used for payoff calculations.
  // FIX: Made the property 'final'.
  final double totalAmount;

  /// The monthly payment for the expense.
  // FIX: Made the property 'final'.
  final double monthlyPayment;

  /// The icon representing the expense.
  // FIX: Made the property 'final'.
  final IconData icon;

  /// A flag indicating if this is a payoff expense.
  // FIX: Made the property 'final'.
  final bool isPayoff;

  /// Creates a new [ExpenseItem].
  // FIX: Added 'const' to the constructor.
  const ExpenseItem({
    required this.name,
    required this.monthlyPayment,
    required this.icon,
    required this.totalAmount, // It's better to make this required for clarity
    required this.isPayoff,     // and this one too.
  });

  /// Calculates the number of months to pay off the expense if it's a payoff expense.
  ///
  /// Returns `null` if it's not a payoff expense or the monthly payment is zero or negative.
  int? get monthsToPayOff {
    if (!isPayoff || monthlyPayment <= 0) return null;
    // Avoid division by zero if totalAmount is also zero.
    if (totalAmount == 0) return 0;
    return (totalAmount / monthlyPayment).ceil();
  }

  /// Creates an [ExpenseItem] from a JSON map.
  factory ExpenseItem.fromJson(Map<String, dynamic> json) {
    return ExpenseItem(
      name: json['name'],
      monthlyPayment: json['monthlyPayment'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
      // Ensure we handle null values gracefully from older saved data.
      totalAmount: json['totalAmount'] ?? 0.0,
      isPayoff: json['isPayoff'] ?? false,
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
