import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum SavingType {
  goalBased,
  general,
}

/// Represents a saving item, which can be for a specific goal or general savings.
class SavingItem {  final String name;
final double monthlyContribution;
final IconData icon;
final SavingType type;
final double totalAmount;
final DateTime? targetDate;

const SavingItem({
  required this.name,
  required this.monthlyContribution,
  required this.icon,
  this.type = SavingType.general,
  this.totalAmount = 0.0,
  this.targetDate,
});

/// Calculates the time to reach the saving goal and returns it as a formatted string.
/// This is used when the user provides a monthly contribution.
/// Returns an empty string if it's not a valid goal-based saving.
String get timeToGoal {
  // This is the getter that was missing.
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

/// Formats the target date into a readable string like "Goal: January 2026".
/// This is used when the user provides a target date.
/// Returns an empty string if it's not a valid goal-based saving with a date.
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
    'monthlyContribution': monthlyContribution,
    'icon': icon.codePoint,
    'type': type.name,
    'totalAmount': totalAmount,
    'targetDate': targetDate?.toIso8601String(),
  };
}

/// Creates a [SavingItem] from a JSON map.
factory SavingItem.fromJson(Map<String, dynamic> json) {
  return SavingItem(
    name: json['name'],
    icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
    monthlyContribution: (json['monthlyContribution'] as num).toDouble(),
    type: SavingType.values.firstWhere(
          (e) => e.name == json['type'],
      orElse: () => SavingType.general,
    ),
    totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
    targetDate: json['targetDate'] != null
        ? DateTime.parse(json['targetDate'])
        : null,
  );
}
}
