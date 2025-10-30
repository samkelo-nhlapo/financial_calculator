// lib/core/services/local_storage_service.dart
import 'dart:convert';
import 'package:logging/logging.dart'; // 1. Add logging import
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/finance/models/transaction_item.dart';
import '../../features/finance/models/expense_item.dart';
import '../../features/finance/models/saving_item.dart';
import '../../features/finance/models/deleted_item.dart';

class LocalStorageService {
  // 2. Create a logger specific to this service for better context.
  final _log = Logger('LocalStorageService');

  static const String _incomesKey = 'incomes';
  static const String _expensesKey = 'expenses';
  static const String _savingsKey = 'savings';
  static const String _recentlyDeletedKey = 'recentlyDeleted';

  /// Saves all financial data to persistent storage.
  Future<void> saveData({
    required List<TransactionItem> incomes,
    required List<ExpenseItem> expenses,
    required List<SavingItem> savings,
    required List<DeletedItem> recentlyDeleted,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // Serialize the main lists
    await prefs.setString(_incomesKey, jsonEncode(incomes.map((item) => item.toJson()).toList()));
    await prefs.setString(_expensesKey, jsonEncode(expenses.map((item) => item.toJson()).toList()));
    await prefs.setString(_savingsKey, jsonEncode(savings.map((item) => item.toJson()).toList()));

    // The `DeletedItem.toJson` method now correctly handles serializing the inner 'item' and the timestamps.
    await prefs.setString(_recentlyDeletedKey, jsonEncode(recentlyDeleted.map((deleted) => deleted.toJson()).toList()));
  }

  /// Loads all financial data from persistent storage.
  Future<Map<String, List<dynamic>>> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    // Load the JSON strings
    final incomesJson = prefs.getString(_incomesKey);
    final expensesJson = prefs.getString(_expensesKey);
    final savingsJson = prefs.getString(_savingsKey);
    final recentlyDeletedJson = prefs.getString(_recentlyDeletedKey);

    // Deserialize the main lists
    final List<TransactionItem> incomes = incomesJson != null
        ? (jsonDecode(incomesJson) as List).map((i) => TransactionItem.fromJson(i)).toList()
        : [];
    final List<ExpenseItem> expenses = expensesJson != null
        ? (jsonDecode(expensesJson) as List).map((i) => ExpenseItem.fromJson(i)).toList()
        : [];
    final List<SavingItem> savings = savingsJson != null
        ? (jsonDecode(savingsJson) as List).map((i) => SavingItem.fromJson(i)).toList()
        : [];

    // Deserialize the recently deleted list
    final List<DeletedItem> recentlyDeleted = [];
    if (recentlyDeletedJson != null) {
      final List<dynamic> decodedList = jsonDecode(recentlyDeletedJson);
      for (var map in decodedList) {
        try {
          recentlyDeleted.add(DeletedItem.fromJson(map as Map<String, dynamic>));
        } catch (e, stackTrace) {
          // 3. CORRECTED: Use the logger instead of print().
          // This provides the level, message, error object, and stack trace for better debugging.
          _log.severe(
            'Failed to load a deleted item from storage. The data might be corrupt or from an old app version.',
            e,
            stackTrace,
          );
        }
      }
    }

    return {
      'incomes': incomes,
      'expenses': expenses,
      'savings': savings,
      'recentlyDeleted': recentlyDeleted
    };
  }
}
