import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Defines the type of saving plan.
enum SavingType {
  goalBased,
  general,
}

/// Represents a saving item, which can be for a specific goal or general savings.
/// It extends [FinancialItem] to inherit common properties.
class SavingItem extends FinancialItem {
  // This is the descriptive name for the amount in this context.
  final double monthlyContribution;

  final SavingType type;
  final double totalAmount;
  final DateTime? targetDate;

  // The constructor correctly initializes the parent's 'amount' field
  // by passing the value of 'monthlyContribution' to it.
  const SavingItem({
    required super.name,
    required super.icon,
    required this.monthlyContribution,
    this.type = SavingType.general,
    this.totalAmount = 0.0,
    this.targetDate,
  }) : super(amount: monthlyContribution); // This line maps monthlyContribution to the parent's amount.

  /// Calculates the time to reach the goal when a monthly contribution is set.
  String get timeToGoal {
    if (type != SavingType.goalBased || totalAmount <= 0 || monthlyContribution <= 0) {
      return '';
    }
    final totalMonths = (totalAmount / monthlyContribution).ceil();
    if (totalMonths > 12) {
      final years = totalMonths ~/ 12;
      final remainingMonths = totalMonths % 12;
      final yearString = '$years year${years > 1 ? 's' : ''}';
      if (remainingMonths == 0) {
        return '$yearString to reach goal';
      } else {
        final monthString = '$remainingMonths month${remainingMonths > 1 ? 's' : ''}';
        return '$yearString and $monthString to reach goal';
      }
    } else {
      return '$totalMonths month${totalMonths > 1 ? 's' : ''} to reach goal';
    }
  }

  /// Formats the target date into a readable string when a date is set.
  String get targetDateFormatted {
    if (type == SavingType.goalBased && targetDate != null) {
      return 'Goal: ${DateFormat.yMMMM().format(targetDate!)}';
    }
    return '';
  }

  /// Converts the [SavingItem] to a JSON map for storage.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'icon': icon.codePoint,
      // We save 'monthlyContribution' which is the source of truth for this class.
      'monthlyContribution': monthlyContribution,
      'type': type.name,
      'totalAmount': totalAmount,
      'targetDate': targetDate?.toIso8601String(),
    };
  }

  /// Creates a [SavingItem] from a JSON map.
  factory SavingItem.fromJson(Map<String, dynamic> json) {
    return SavingItem(
      name: json['name'] as String,
      icon: IconData(json['icon'] as int, fontFamily: 'MaterialIcons'),
      // Read the specific field from JSON.
      monthlyContribution: (json['monthlyContribution'] as num?)?.toDouble() ?? 0.0,
      type: SavingType.values.firstWhere(
            (e) => e.name == (json['type'] as String?),
        orElse: () => SavingType.general,
      ),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      targetDate: json['targetDate'] != null ? DateTime.parse(json['targetDate'] as String) : null,
    );
  }
}
