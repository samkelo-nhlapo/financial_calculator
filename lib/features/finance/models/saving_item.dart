// This file defines what a "Saving" item is in our app.
// It's a special kind of financial item with extra details for savings goals.
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// This lets us know if a saving is for a specific goal or just general savings.
enum SavingType {
  goalBased, // For savings with a target amount, like "New Car Fund".
  general,   // For general savings without a specific end goal.
}

// This class represents a single saving item. It has all the basic properties
// of a FinancialItem (name, icon, amount) plus more details for savings.
class SavingItem extends FinancialItem {
  // The amount the user plans to contribute to this saving every month.
  final double monthlyContribution;
  // The type of saving (is it for a goal or just general?).
  final SavingType type;
  // The total amount needed to reach the saving goal.
  final double totalAmount;
  // An optional date for when the user wants to reach their goal.
  final DateTime? targetDate;

  // This is the recipe for creating a new saving item.
  // It takes all the saving details and also passes the required fields up to
  // the parent `FinancialItem` class. Notice that `amount` in the parent is set
  // to `monthlyContribution` here.
  SavingItem({
    super.id,
    required super.name,
    required super.icon,
    required this.monthlyContribution,
    this.type = SavingType.general,
    this.totalAmount = 0.0,
    this.targetDate,
    super.createdAt,
  }) : super(amount: monthlyContribution);

  // This handy method lets us create a copy of a saving item, but with some of the properties changed.
  // It's useful for updating items without changing the original object directly.
  SavingItem copyWith({
    String? id,
    String? name,
    IconData? icon,
    double? monthlyContribution,
    SavingType? type,
    double? totalAmount,
    DateTime? targetDate,
    DateTime? createdAt,
  }) {
    return SavingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      monthlyContribution: monthlyContribution ?? this.monthlyContribution,
      type: type ?? this.type,
      totalAmount: totalAmount ?? this.totalAmount,
      targetDate: targetDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }


  // A "getter" that calculates and returns a friendly message about how long
  // it will take to reach a savings goal.
  String get timeToGoal {
    // We only calculate this if it's a goal-based saving with a valid goal and contribution.
    if (type != SavingType.goalBased || totalAmount <= 0 || monthlyContribution <= 0) {
      return '';
    }
    // Calculate the number of months needed.
    final totalMonths = (totalAmount / monthlyContribution).ceil();

    // If it's more than a year, format it as "X years and Y months".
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
      // Otherwise, just show the number of months.
      return '$totalMonths month${totalMonths > 1 ? 's' : ''} to reach goal';
    }
  }

  // A "getter" that returns a nicely formatted string for the target date, if there is one.
  String get targetDateFormatted {
    if (type == SavingType.goalBased && targetDate != null) {
      // Uses the intl package for nice date formatting, like "January 2025".
      return 'Goal: ${DateFormat.yMMMM().format(targetDate!)}';
    }
    return '';
  }

  // This method converts the `SavingItem` object into a `Map` (a key-value structure).
  // This is essential for saving the data to a file (as JSON).
  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'name': name,
      'icon': icon.codePoint, // We save the icon's unique codepoint, not the icon itself.
      'monthlyContribution': monthlyContribution,
      'type': type.name, // We save the enum's name, like 'goalBased'.
      'totalAmount': totalAmount,
      'targetDate': targetDate?.toIso8601String(), // Save the date as a string if it exists.
    };
  }

  // This is the opposite of `toJson`. It takes a `Map` (usually from JSON)
  // and uses it to create a brand new `SavingItem` object.
  @override
  factory SavingItem.fromJson(Map<String, dynamic> json) {
    return SavingItem(
      id: json['id'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      name: json['name'] as String,
      icon: IconData(json['icon'] as int, fontFamily: 'MaterialIcons'),
      monthlyContribution: (json['monthlyContribution'] as num?)?.toDouble() ?? 0.0,
      // Find the correct SavingType enum from the saved string name.
      type: SavingType.values.firstWhere(
            (e) => e.name == (json['type'] as String?),
        orElse: () => SavingType.general, // Default to 'general' if not found.
      ),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      // If a target date string exists, parse it back into a DateTime object.
      targetDate: json['targetDate'] != null ? DateTime.parse(json['targetDate'] as String) : null,
    );
  }
}
