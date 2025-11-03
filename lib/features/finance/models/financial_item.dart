import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart'; // Add this import for unique IDs

/// An abstract base class for all financial items (Income, Expense, Saving).
/// It ensures that every financial item has common properties.
abstract class FinancialItem {
  // SOLUTION: Add a unique ID for reliable finding and deleting.
  final String id;
  final String name;
  final IconData icon;
  final double amount;
  // SOLUTION: Add a creation timestamp.
  final DateTime createdAt;

  // The constructor is updated to handle the new properties.
  // It will automatically generate a new ID and timestamp if they are not provided,
  // which is perfect for creating new items.
  FinancialItem({
    String? id, // ID is optional, will be generated if null.
    required this.name,
    required this.icon,
    required this.amount,
    DateTime? createdAt, // createdAt is optional, defaults to now().
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  // Add an abstract toJson method to ensure all children can be serialized.
  Map<String, dynamic> toJson();
}
