import 'package:flutter/material.dart';

/// An abstract base class for all financial items (Income, Expense, Saving).
/// It ensures that every financial item has a 'name', an 'icon', and an 'amount'.
abstract class FinancialItem {
  final String name;
  final IconData icon;
  // This is the line that was likely missing or incorrect.
  final double amount;

  const FinancialItem({
    required this.name,
    required this.icon,
    // Add 'amount' to the constructor.
    required this.amount,
  });
}
