import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum SavingType {
  goalBased,
  general,
}

class SavingItem extends FinancialItem {
  final double monthlyContribution;
  final SavingType type;
  final double totalAmount;
  final DateTime? targetDate;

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

  String get targetDateFormatted {
    if (type == SavingType.goalBased && targetDate != null) {
      return 'Goal: ${DateFormat.yMMMM().format(targetDate!)}';
    }
    return '';
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'name': name,
      'icon': icon.codePoint,
      'monthlyContribution': monthlyContribution,
      'type': type.name,
      'totalAmount': totalAmount,
      'targetDate': targetDate?.toIso8601String(),
    };
  }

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
      type: SavingType.values.firstWhere(
            (e) => e.name == (json['type'] as String?),
        orElse: () => SavingType.general,
      ),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      targetDate: json['targetDate'] != null ? DateTime.parse(json['targetDate'] as String) : null,
    );
  }
}
