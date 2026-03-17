// This file defines what an "Expense" is in our app. It's a more detailed kind of financial item.
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';

// This enum helps us keep track of how often a recurring payment happens.
enum PaymentFrequency {
  daily,
  weekly,
  monthly,
}

// This enum describes what kind of expense it is, so we can show a relevant icon.
enum ExpenseCategory {
  general,
  housing,
  utilities,
  internet,
  groceries,
  transport,
  health,
  insurance,
  debt,
  education,
  entertainment,
  subscriptions,
}

extension ExpenseCategoryIcon on ExpenseCategory {
  IconData get icon {
    switch (this) {
      case ExpenseCategory.general:
        return Icons.receipt_long;
      case ExpenseCategory.housing:
        return Icons.house;
      case ExpenseCategory.utilities:
        return Icons.bolt;
      case ExpenseCategory.internet:
        return Icons.wifi;
      case ExpenseCategory.groceries:
        return Icons.shopping_cart;
      case ExpenseCategory.transport:
        return Icons.directions_car;
      case ExpenseCategory.health:
        return Icons.health_and_safety;
      case ExpenseCategory.insurance:
        return Icons.shield;
      case ExpenseCategory.debt:
        return Icons.credit_card;
      case ExpenseCategory.education:
        return Icons.school;
      case ExpenseCategory.entertainment:
        return Icons.movie;
      case ExpenseCategory.subscriptions:
        return Icons.subscriptions;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.general:
        return const Color(0xFF64748B);
      case ExpenseCategory.housing:
        return const Color(0xFF0EA5E9);
      case ExpenseCategory.utilities:
        return const Color(0xFFF59E0B);
      case ExpenseCategory.internet:
        return const Color(0xFF22C55E);
      case ExpenseCategory.groceries:
        return const Color(0xFF10B981);
      case ExpenseCategory.transport:
        return const Color(0xFF3B82F6);
      case ExpenseCategory.health:
        return const Color(0xFFEF4444);
      case ExpenseCategory.insurance:
        return const Color(0xFF6366F1);
      case ExpenseCategory.debt:
        return const Color(0xFFF97316);
      case ExpenseCategory.education:
        return const Color(0xFF8B5CF6);
      case ExpenseCategory.entertainment:
        return const Color(0xFFEC4899);
      case ExpenseCategory.subscriptions:
        return const Color(0xFF14B8A6);
    }
  }
}

ExpenseCategory? _parseExpenseCategory(String? value) {
  if (value == null) return null;
  for (final category in ExpenseCategory.values) {
    if (category.name == value) return category;
  }
  return null;
}

// This class represents a single expense. It has all the basic properties of a
// FinancialItem (like name, icon, amount) but adds more specific details for expenses.
class ExpenseItem extends FinancialItem {
  // The regular payment amount for the selected frequency.
  final double monthlyPayment;
  // The total amount of a debt or large purchase that is being paid off over time.
  final double totalAmount;
  // A simple flag to check if this expense is part of a payoff plan.
  final bool isPayoff;
  // How often the payment occurs (daily, weekly, monthly).
  final PaymentFrequency paymentFrequency;
  // Optional category for this expense (used to pick specialized icons).
  final ExpenseCategory? category;

  // This is the recipe for creating a new expense.
  // It takes all the expense details and also passes the required fields up to the parent `FinancialItem` class.
  // Notice how `amount` in the parent is set to `monthlyPayment` here.
  ExpenseItem({
    super.id,
    required super.name,
    IconData? icon,
    this.category,
    required this.monthlyPayment,
    this.totalAmount = 0.0,
    this.isPayoff = false,
    this.paymentFrequency = PaymentFrequency.monthly,
    super.createdAt,
  }) : super(
          icon: icon ?? category?.icon ?? ExpenseCategory.general.icon,
          amount: monthlyPayment,
        );

  // Prefer category-driven icons when available.
  IconData get displayIcon => category?.icon ?? icon;

  static const double _weeksPerMonth = 52 / 12;
  static const double _daysPerMonth = 365 / 12;

  // Normalize the entered amount to a monthly equivalent for budgeting totals.
  double get monthlyEquivalent {
    switch (paymentFrequency) {
      case PaymentFrequency.daily:
        return monthlyPayment * _daysPerMonth;
      case PaymentFrequency.weekly:
        return monthlyPayment * _weeksPerMonth;
      case PaymentFrequency.monthly:
        return monthlyPayment;
    }
  }

  // This handy method lets us create a copy of an expense, but with some of the properties changed.
  // It's useful for updating items without modifying the original object directly.
  ExpenseItem copyWith({
    String? id,
    String? name,
    IconData? icon,
    ExpenseCategory? category,
    double? monthlyPayment,
    double? totalAmount,
    bool? isPayoff,
    PaymentFrequency? paymentFrequency,
    DateTime? createdAt,
  }) {
    final resolvedCategory = category ?? this.category;
    final resolvedIcon =
        icon ?? (category != null ? category.icon : this.icon);
    return ExpenseItem(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: resolvedIcon,
      category: resolvedCategory,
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
      'category': category?.name,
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
    final category = _parseExpenseCategory(json['category'] as String?);
    return ExpenseItem(
      id: json['id'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      name: json['name'] as String,
      icon: IconData(json['icon'] as int, fontFamily: 'MaterialIcons'),
      category: category,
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
