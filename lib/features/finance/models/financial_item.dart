// This file defines the base class for all our financial items.
// Think of it as a template that other, more specific items (like Income, Expense, Saving) can build on.
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

// An abstract class means you can't create an instance of `FinancialItem` directly.
// Instead, you create instances of classes that *extend* it, like `ExpenseItem`.
abstract class FinancialItem {
  // A unique identifier for this item. This helps us find, update, or delete specific items.
  // It's automatically generated if not provided.
  final String id;

  // The name of the item, like "Paycheck" or "Groceries".
  final String name;

  // The icon to display next to the item in the UI.
  final IconData icon;

  // The monetary value of the item.
  final double amount;

  // The date and time this item was created.
  // It's automatically set to the current time if not provided.
  final DateTime createdAt;

  // This is the constructor.
  // When creating a new financial item, you must provide a name, icon, and amount.
  // The `id` and `createdAt` are optional; if you don't provide them, they'll be created for you.
  FinancialItem({
    String? id, // You can pass an ID if you have one, otherwise a new one is made.
    required this.name,
    required this.icon,
    required this.amount,
    DateTime? createdAt, // You can pass a creation date, or it will be set to now.
  })  : id = id ?? const Uuid().v4(), // If `id` is null, generate a new unique ID.
        createdAt = createdAt ?? DateTime.now(); // If `createdAt` is null, use the current time.

  // This is an abstract method. It means that any class that extends `FinancialItem`
  // must provide its own way to turn itself into a `Map`.
  // This is super useful for saving the data to a file or database (usually in JSON format).
  Map<String, dynamic> toJson();
}
