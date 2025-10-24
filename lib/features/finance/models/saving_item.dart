// lib/features/finance/models/saving_item.dart
import 'package:flutter/material.dart';

enum SavingType { goalBased, fixedPeriod }

class SavingItem {
  String name;
  double monthlyContribution;
  IconData icon;
  SavingType type;
  double? goalAmount;
  int? periodInMonths;

  SavingItem({
    required this.name,
    required this.monthlyContribution,
    required this.icon,
    required this.type,
    this.goalAmount,
    this.periodInMonths,
  });

  int? get monthsToReachGoal {
    if (type != SavingType.goalBased || monthlyContribution <= 0 || goalAmount == null) {
      return null;
    }
    return (goalAmount! / monthlyContribution).ceil();
  }

  double? get totalSavedAtEnd {
    if (type != SavingType.fixedPeriod || periodInMonths == null) return null;
    return monthlyContribution * periodInMonths!;
  }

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
