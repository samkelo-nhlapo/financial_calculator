import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';

/// Defines the possible payment frequencies for a payoff expense.
enum PaymentFrequency {
  daily,
  weekly,
  monthly,
}

/// Represents an expense, which can be a recurring cost or a debt to be paid off.
/// It extends [FinancialItem] to inherit common properties.
class ExpenseItem extends FinancialItem {
  final double monthlyPayment;
  final double totalAmount;
  final bool isPayoff;
  final PaymentFrequency paymentFrequency;

  // SOLUTION: Remove 'const' and add 'id' and 'createdAt' to the constructor.
  ExpenseItem({
    super.id, // For reconstructing from JSON
    required super.name,
    required super.icon,
    required this.monthlyPayment,
    this.totalAmount = 0.0,
    this.isPayoff = false,
    this.paymentFrequency = PaymentFrequency.monthly,
    super.createdAt, // For reconstructing from JSON
    // The parent's 'amount' field is now initialized by passing 'monthlyPayment'.
  }) : super(amount: monthlyPayment);

  /// Calculates the payoff time and returns it as a formatted string.
  String get payoffTime {
    if (!isPayoff || totalAmount <= 0 || monthlyPayment <= 0) {
      return '';
    }
    // ... (rest of the getter remains unchanged)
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

  /// Converts the [ExpenseItem] to a JSON map for storage.
  @override
  Map<String, dynamic> toJson() {
    return {
      // SOLUTION: Add id and createdAt to the JSON output.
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

  /// Creates an [ExpenseItem] from a JSON map.
  @override
  factory ExpenseItem.fromJson(Map<String, dynamic> json) {
    return ExpenseItem(
      // SOLUTION: Read id and createdAt from the JSON map.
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
