// lib/core/services/local_storage_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Import all the models the service needs to know about for serialization
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';

class LocalStorageService {
  // --- THIS IS THE FIX ---
  // 1. Add a final field for SharedPreferences.
  final SharedPreferences _prefs;

  // 2. Create a constructor that requires the SharedPreferences instance.
  LocalStorageService(this._prefs);

  static const _incomesKey = 'incomes';
  static const _expensesKey = 'expenses';
  static const _savingsKey = 'savings';
  static const _deletedKey = 'recentlyDeleted';

  Future<void> saveData({
    required List<TransactionItem> incomes,
    required List<ExpenseItem> expenses,
    required List<SavingItem> savings,
    required List<DeletedItem> recentlyDeleted,
  }) async {
    // 3. Remove `await SharedPreferences.getInstance()`. Use the instance from the constructor.
    // final prefs = await SharedPreferences.getInstance();

    String encodeList(List<dynamic> list) => json.encode(list.map((item) => item.toJson()).toList());

    await _prefs.setString(_incomesKey, encodeList(incomes));
    await _prefs.setString(_expensesKey, encodeList(expenses));
    await _prefs.setString(_savingsKey, encodeList(savings));
    await _prefs.setString(_deletedKey, encodeList(recentlyDeleted));
  }

  Future<Map<String, List<dynamic>>> loadData() async {
    // 4. Remove `await SharedPreferences.getInstance()`. Use the instance from the constructor.
    // final prefs = await SharedPreferences.getInstance();

    // Generic helper function to decode lists safely.
    List<T> decodeList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
      try {
        final jsonString = _prefs.getString(key);
        if (jsonString != null) {
          final decoded = json.decode(jsonString) as List;
          return decoded.map((data) => fromJson(data)).toList();
        }
      } catch (e) {
        // If decoding fails for any reason (e.g., malformed JSON),
        // return an empty list.
        return [];
      }
      // If the key doesn't exist, return an empty list.
      return [];
    }

    // Use the helper function for each category.
    final incomes = decodeList(_incomesKey, TransactionItem.fromJson);
    final expenses = decodeList(_expensesKey, ExpenseItem.fromJson);
    final savings = decodeList(_savingsKey, SavingItem.fromJson);
    final recentlyDeleted = decodeList(_deletedKey, DeletedItem.fromJson);

    return {
      'incomes': incomes,
      'expenses': expenses,
      'savings': savings,
      'recentlyDeleted': recentlyDeleted,
    };
  }
}
