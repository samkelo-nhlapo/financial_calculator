// lib/features/finance/models/saving_item.dart
import 'package:flutter/material.dart';

/// The type of saving plan.
enum SavingType {
  /// A saving plan with a specific goal amount to reach.
  goalBased,

  /// A saving plan with a fixed duration.
  fixedPeriod
}

/// Represents a saving plan item.
class SavingItem {
  /// The name of the saving plan.
  String name;

  /// The amount contributed monthly to the saving plan.
  double monthlyContribution;

  /// The icon representing the saving plan.
  IconData icon;

  /// The type of the saving plan.
  SavingType type;

  /// The target amount for a goal-based saving plan. Can be null.
  double? goalAmount;

  /// The duration in months for a fixed-period saving plan. Can be null.
  int? periodInMonths;

  /// Creates a new [SavingItem].
  SavingItem({
    required this.name,
    required this.monthlyContribution,
    required this.icon,
    required this.type,
    this.goalAmount,
    this.periodInMonths,
  });

  /// Calculates the number of months to reach the saving goal for a goal-based plan.
  ///
  /// Returns `null` if the plan is not goal-based, the contribution is zero or negative,
  /// or the goal amount is not set.
  int? get monthsToReachGoal {
    if (type != SavingType.goalBased || monthlyContribution <= 0 || goalAmount == null) {
      return null;
    }
    return (goalAmount! / monthlyContribution).ceil();
  }

  /// Calculates the total amount saved at the end of a fixed-period plan.
  ///
  /// Returns `null` if the plan is not a fixed-period plan or the period is not set.
  double? get totalSavedAtEnd {
    if (type != SavingType.fixedPeriod || periodInMonths == null) return null;
    return monthlyContribution * periodInMonths!;
  }

  /// Creates a [SavingItem] from a JSON map.
  factory SavingItem.fromJson(Map<String, dynamic> json) {
    return SavingItem(
      name: json['name'],
      monthlyContribution: json['monthlyContribution'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
      type: SavingType.values[json['type']],
      goalAmount: json['goalAmount'],
      periodInMonths: json['periodInMonths'],
    );
  }

  /// Converts the [SavingItem] to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'monthlyContribution': monthlyContribution,
      'icon': icon.codePoint,
      'type': type.index,
      'goalAmount': goalAmount,
      'periodInMonths': periodInMonths,
    };
  }
}
