// This file defines what an "Expense" is in our app. It's a more detailed kind of financial item.
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';

// This enum helps us keep track of how often a recurring payment happens.
enum PaymentFrequency {
  daily,
  weekly,
  monthly,
}

// This class represents a single expense. It has all the basic properties of a
// FinancialItem (like name, icon, amount) but adds more specific details for expenses.
class ExpenseItem extends FinancialItem {
  // The regular payment amount. For a one-time expense, this is just the total amount.
  final double monthlyPayment;
  // The total amount of a debt or large purchase that is being paid off over time.
  final double totalAmount;
  // A simple flag to check if this expense is part of a payoff plan.
  final bool isPayoff;
  // How often the payment occurs (daily, weekly, monthly).
  final PaymentFrequency paymentFrequency;

  // This is the recipe for creating a new expense.
  // It takes all the expense details and also passes the required fields up to the parent `FinancialItem` class.
  // Notice how `amount` in the parent is set to `monthlyPayment` here.
  ExpenseItem({
    super.id,
    required super.name,
    required super.icon,
    required this.monthlyPayment,
    this.totalAmount = 0.0,
    this.isPayoff = false,
    this.paymentFrequency = PaymentFrequency.monthly,
    super.createdAt,
  }) : super(amount: monthlyPayment);

  // This handy method lets us create a copy of an expense, but with some of the properties changed.
  // It's useful for updating items without modifying the original object directly.
  ExpenseItem copyWith({
    String? id,
    String? name,
    IconData? icon,
    double? monthlyPayment,
    double? totalAmount,
    bool? isPayoff,
    PaymentFrequency? paymentFrequency,
    DateTime? createdAt,
  }) {
    return ExpenseItem(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      monthlyPayment: monthlyPayment ?? this.monthlyPayment,
      totalAmount: totalAmount ?? this.totalAmount,
      isPayoff: isPayoff ?? this.isPayoff,
      paymentFrequency: paymentFrequency ?? this.paymentFrequency,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // This is a "getter" that calculates and returns a human-readable string
  // describing how long it will take to pay off a debt, based on the total amount
  // and the recurring payment amount.
  String get payoffTime {
    if (!isPayoff || totalAmount <= 0 || monthlyPayment <= 0) {
      return '';
    }
    final double periodsToPayoff = totalAmount / monthlyPayment;

    switch (paymentFrequency) {
      case PaymentFrequency.daily:
        return '${periodsToPayoff.ceil()} days to payoff';
      case PaymentFrequency.weekly:
        return '${periodsToPayoff.ceil()} weeks to payoff';
      case PaymentFrequency.monthly:
        final totalMonths = periodsToPayoff.ceil();
        if (totalMonths > 12) {
          final years = totalMonths ~/ 12;
          final remainingMonths = totalMonths % 12;
          final yearString = '$years year${years > 1 ? 's' : ''}';
          if (remainingMonths == 0) {
            return '$yearString to payoff';
          } else {
            final monthString = '$remainingMonths month${remainingMonths > 1 ? 's' : ''}';
            return '$yearString and $monthString to payoff';
          }
        } else {
          return '$totalMonths month${totalMonths > 1 ? 's' : ''} to payoff';
        }
    }
  }

  // This method converts the `ExpenseItem` object into a `Map` (a key-value structure).
  // This is essential for saving the expense data to a file (as JSON).
  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'name': name,
      'icon': icon.codePoint,
      'monthlyPayment': monthlyPayment,
      'totalAmount': totalAmount,
      'isPayoff': isPayoff,
      'paymentFrequency': paymentFrequency.name,
    };
  }

  // This is the opposite of `toJson`. It takes a `Map` (usually decoded from JSON)
  // and uses it to create a brand new `ExpenseItem` object.
  // It includes fallback values just in case some data is missing from the saved file.
  @override
  factory ExpenseItem.fromJson(Map<String, dynamic> json) {
    return ExpenseItem(
      id: json['id'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      name: json['name'] as String,
      icon: IconData(json['icon'] as int, fontFamily: 'MaterialIcons'),
      monthlyPayment: (json['monthlyPayment'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      isPayoff: json['isPayoff'] as bool? ?? false,
      paymentFrequency: PaymentFrequency.values.firstWhere(
        (e) => e.name == (json['paymentFrequency'] as String?),
        orElse: () => PaymentFrequency.monthly,
      ),
    );
  }
}
