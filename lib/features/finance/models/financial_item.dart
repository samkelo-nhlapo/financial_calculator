import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

abstract class FinancialItem {
  final String id;
  final String name;
  final IconData icon;
  final double amount;
  final DateTime createdAt;

  FinancialItem({
    String? id,
    required this.name,
    required this.icon,
    required this.amount,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson();
}
