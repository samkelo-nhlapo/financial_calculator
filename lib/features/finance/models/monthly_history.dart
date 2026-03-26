import 'dart:collection';

import 'package:flutter/material.dart';

enum MonthlyHistoryCategory {
  income,
  expense,
  saving,
}

class MonthlyHistoryEntry {
  const MonthlyHistoryEntry({
    required this.itemId,
    required this.category,
    required this.name,
    required this.icon,
    required this.amount,
    required this.occursOn,
    required this.isRecurring,
  });

  final String itemId;
  final MonthlyHistoryCategory category;
  final String name;
  final IconData icon;
  final double amount;
  final DateTime occursOn;
  final bool isRecurring;

  double get signedAmount =>
      category == MonthlyHistoryCategory.income ? amount : -amount;

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'category': category.name,
      'name': name,
      'icon': icon.codePoint,
      'amount': amount,
      'occursOn': occursOn.toIso8601String(),
      'isRecurring': isRecurring,
    };
  }

  factory MonthlyHistoryEntry.fromJson(Map<String, dynamic> json) {
    return MonthlyHistoryEntry(
      itemId: json['itemId'] as String? ?? '',
      category: MonthlyHistoryCategory.values.firstWhere(
        (value) => value.name == json['category'],
        orElse: () => MonthlyHistoryCategory.expense,
      ),
      name: json['name'] as String? ?? '',
      icon: IconData(
        (json['icon'] as num?)?.toInt() ?? Icons.circle.codePoint,
        fontFamily: 'MaterialIcons',
      ),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      occursOn: json['occursOn'] != null
          ? DateTime.parse(json['occursOn'] as String)
          : DateTime.now(),
      isRecurring: json['isRecurring'] as bool? ?? false,
    );
  }
}

class MonthlyHistorySnapshot {
  MonthlyHistorySnapshot({
    required DateTime month,
    required List<MonthlyHistoryEntry> entries,
  })  : month = DateTime(month.year, month.month),
        entries = List<MonthlyHistoryEntry>.unmodifiable(
          List<MonthlyHistoryEntry>.from(entries)
            ..sort((a, b) {
              final dateCompare = a.occursOn.compareTo(b.occursOn);
              if (dateCompare != 0) {
                return dateCompare;
              }
              final categoryCompare = a.category.index.compareTo(
                b.category.index,
              );
              if (categoryCompare != 0) {
                return categoryCompare;
              }
              return a.name.compareTo(b.name);
            }),
        );

  final DateTime month;
  final List<MonthlyHistoryEntry> entries;

  double get totalIncome => _totalFor(MonthlyHistoryCategory.income);
  double get totalExpenses => _totalFor(MonthlyHistoryCategory.expense);
  double get totalSavings => _totalFor(MonthlyHistoryCategory.saving);
  double get disposableIncome => totalIncome - totalExpenses - totalSavings;

  bool get isEmpty => entries.isEmpty;

  Map<String, dynamic> toJson() {
    return {
      'month': month.toIso8601String(),
      'entries': entries.map((entry) => entry.toJson()).toList(),
    };
  }

  factory MonthlyHistorySnapshot.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'];

    return MonthlyHistorySnapshot(
      month: json['month'] != null
          ? DateTime.parse(json['month'] as String)
          : DateTime.now(),
      entries: rawEntries is Iterable
          ? rawEntries
              .whereType<Map>()
              .map(
                (entry) => MonthlyHistoryEntry.fromJson(
                  Map<String, dynamic>.from(entry),
                ),
              )
              .toList(growable: false)
          : const <MonthlyHistoryEntry>[],
    );
  }

  SplayTreeMap<DateTime, List<MonthlyHistoryEntry>> get entriesByDay {
    final groupedEntries = SplayTreeMap<DateTime, List<MonthlyHistoryEntry>>(
      (a, b) => a.compareTo(b),
    );

    for (final entry in entries) {
      final day = DateUtils.dateOnly(entry.occursOn);
      groupedEntries.putIfAbsent(day, () => <MonthlyHistoryEntry>[]).add(entry);
    }

    return groupedEntries;
  }

  double _totalFor(MonthlyHistoryCategory category) {
    return entries
        .where((entry) => entry.category == category)
        .fold(0.0, (sum, entry) => sum + entry.amount);
  }
}
