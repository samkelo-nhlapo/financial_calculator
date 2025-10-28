import 'package:flutter/material.dart';

// Defines the possible payment frequencies for a payoff expense.
enum PaymentFrequency {
  daily,
  weekly,
  monthly,
}

/// Represents an expense item, which can be a recurring cost or a debt to be paid off.
class ExpenseItem {
  final String name;
  final double monthlyPayment; // Represents the payment amount per frequency period
  final IconData icon;
  final double totalAmount;
  final bool isPayoff;
  final PaymentFrequency paymentFrequency;

  const ExpenseItem({
    required this.name,
    required this.monthlyPayment,
    required this.icon,
    required this.totalAmount,
    required this.isPayoff,
    this.paymentFrequency = PaymentFrequency.monthly,
  });

  /// Calculates the payoff time and returns it as a formatted string.
  /// Example: "1 year and 3 months to payoff", "52 weeks to payoff".
  /// Returns an empty string if it's not a valid payoff expense.
  String get payoffTime {
    if (!isPayoff || totalAmount <= 0 || monthlyPayment <= 0) {
      return '';
    }

    // Calculate how many payment periods are needed.
    final double periodsToPayoff = totalAmount / monthlyPayment;

    switch (paymentFrequency) {
      case PaymentFrequency.daily:
        return '${periodsToPayoff.ceil()} days to payoff';
      case PaymentFrequency.weekly:
        return '${periodsToPayoff.ceil()} weeks to payoff';

    // --- START: MODIFIED LOGIC ---
      case PaymentFrequency.monthly:
        final totalMonths = periodsToPayoff.ceil();

        if (totalMonths > 12) {
          final years = totalMonths ~/ 12; // Integer division for full years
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
    // --- END: MODIFIED LOGIC ---
    }
  }

  /// Converts the [ExpenseItem] to a JSON map for storage.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'monthlyPayment': monthlyPayment,
      'icon': icon.codePoint,
      'totalAmount': totalAmount,
      'isPayoff': isPayoff,
      'paymentFrequency': paymentFrequency.name, // Save the enum as a string
    };
  }

  /// Creates an [ExpenseItem] from a JSON map.
  factory ExpenseItem.fromJson(Map<String, dynamic> json) {
    return ExpenseItem(
      name: json['name'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
      monthlyPayment: (json['monthlyPayment'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      isPayoff: json['isPayoff'] ?? false,
      // Safely read the frequency from JSON, providing a fallback for older data
      paymentFrequency: PaymentFrequency.values.firstWhere(
            (e) => e.name == json['paymentFrequency'],
        orElse: () => PaymentFrequency.monthly, // Default for old entries
      ),
    );
  }
}
