import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';

enum PaymentFrequency {
  daily,
  weekly,
  monthly,
}

class ExpenseItem extends FinancialItem {
  final double monthlyPayment;
  final double totalAmount;
  final bool isPayoff;
  final PaymentFrequency paymentFrequency;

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
