// lib/core/services/local_storage_service.dart

import 'dart:convert';
// --- FIX 1: Import this to use ChangeNotifier ---
import 'package:flutter/foundation.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/monthly_history.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- FIX 2: Make the class a "ChangeNotifier" using the 'with' keyword ---
class LocalStorageService with ChangeNotifier {
  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  static const int defaultRecurringIncomeReminderDays = 3;

  static const _incomesKey = 'incomes';
  static const _expensesKey = 'expenses';
  static const _savingsKey = 'savings';
  static const _deletedKey = 'recentlyDeleted';
  static const _monthlyHistoryKey = 'monthlyHistorySnapshots';
  static const _activeFinanceMonthKey = 'activeFinanceMonth';
  static const _firstLaunchKey = 'has_launched_before';
  static const _authEnabledKey = 'is_auth_enabled';
  static const _recurringIncomeReminderDaysKey =
      'recurring_income_reminder_days';
  static const _currencyCodeKey = 'preferred_currency_code';

  // --- METHODS ---

  // (saveData and loadData can remain unchanged)

  /// Checks if this is the first time the user has launched the app.
  Future<bool> isFirstLaunch() async {
    final hasLaunched = _prefs.getBool(_firstLaunchKey) ?? false;
    if (!hasLaunched) {
      await _prefs.setBool(_firstLaunchKey, true);
      return true;
    }
    return false;
  }

  // --- FIX 3: Update this method ---
  /// Saves the user's choice and notifies listening widgets of the change.
  Future<void> setAuthEnabled(bool isEnabled) async {
    await _prefs.setBool(_authEnabledKey, isEnabled);
    // This is the crucial line: it tells any widget "watching" this service to rebuild.
    notifyListeners();
  }

  /// Checks if the user has enabled biometric/local authentication.
  bool isAuthEnabled() {
    return _prefs.getBool(_authEnabledKey) ?? false;
  }

  int getRecurringIncomeReminderDays() {
    return _prefs.getInt(_recurringIncomeReminderDaysKey) ??
        defaultRecurringIncomeReminderDays;
  }

  Future<void> setRecurringIncomeReminderDays(int days) async {
    await _prefs.setInt(_recurringIncomeReminderDaysKey, days);
    notifyListeners();
  }

  String? getCurrencyCode() {
    final currencyCode = _prefs.getString(_currencyCodeKey);
    if (currencyCode == null || currencyCode.trim().isEmpty) {
      return null;
    }
    return currencyCode.toUpperCase();
  }

  Future<void> setCurrencyCode(String? currencyCode) async {
    final normalizedCode = currencyCode?.trim().toUpperCase();
    if (normalizedCode == null || normalizedCode.isEmpty) {
      await _prefs.remove(_currencyCodeKey);
    } else {
      await _prefs.setString(_currencyCodeKey, normalizedCode);
    }
    notifyListeners();
  }

  // This function takes all the financial data and saves it to the device.
  Future<void> saveData({
    required List<TransactionItem> incomes,
    required List<ExpenseItem> expenses,
    required List<SavingItem> savings,
    required List<DeletedItem> recentlyDeleted,
  }) async {
    // A helper function to turn a list of items into a JSON string.
    // JSON is a text format that's easy for computers to read and write.
    String encodeList(List<dynamic> list) =>
        json.encode(list.map((item) => item.toJson()).toList());

    // We save each list as a separate string in SharedPreferences.
    await _prefs.setString(_incomesKey, encodeList(incomes));
    await _prefs.setString(_expensesKey, encodeList(expenses));
    await _prefs.setString(_savingsKey, encodeList(savings));
    await _prefs.setString(_deletedKey, encodeList(recentlyDeleted));
  }

  Future<void> saveMonthlyHistorySnapshots(
    List<MonthlyHistorySnapshot> snapshots,
  ) async {
    final encoded = json.encode(
      snapshots.map((snapshot) => snapshot.toJson()).toList(),
    );
    await _prefs.setString(_monthlyHistoryKey, encoded);
  }

  Future<void> saveActiveFinanceMonth(DateTime month) async {
    final normalizedMonth = DateTime(month.year, month.month);
    await _prefs.setString(
      _activeFinanceMonthKey,
      normalizedMonth.toIso8601String(),
    );
  }

  // This function loads all the data from the device's storage.
  Future<Map<String, List<dynamic>>> loadData() async {
    // A helper function to read a JSON string from storage and turn it back into a list of items.
    List<T> decodeList<T>(
        String key, T Function(Map<String, dynamic>) fromJson) {
      try {
        // Get the saved string for the given key.
        final jsonString = _prefs.getString(key);
        if (jsonString != null) {
          // If we found a string, decode it from JSON into a List.
          final decoded = json.decode(jsonString);
          if (decoded is! List) {
            return [];
          }
          // Then, for each item in the list, use the provided `fromJson` function
          // to turn the map back into a proper object (like TransactionItem).
          final items = <T>[];
          for (final data in decoded) {
            try {
              if (data is Map<String, dynamic>) {
                items.add(fromJson(data));
              } else if (data is Map) {
                items.add(fromJson(Map<String, dynamic>.from(data)));
              }
            } catch (e) {
              debugPrint('Skipping invalid $key entry: $e');
            }
          }
          return items;
        }
      } catch (e) {
        // If anything goes wrong (e.g., the data is corrupted), we just return an empty list.
        return [];
      }
      // If there was no data for the key, return an empty list.
      return [];
    }

    // Load each list of data from storage.
    final incomes = decodeList(_incomesKey, TransactionItem.fromJson);
    final expenses = decodeList(_expensesKey, ExpenseItem.fromJson);
    final savings = decodeList(_savingsKey, SavingItem.fromJson);
    final recentlyDeleted = decodeList(_deletedKey, DeletedItem.fromJson);

    // Return all the loaded data in a map, so it's easy to access.
    return {
      'incomes': incomes,
      'expenses': expenses,
      'savings': savings,
      'recentlyDeleted': recentlyDeleted,
    };
  }

  Future<List<MonthlyHistorySnapshot>> loadMonthlyHistorySnapshots() async {
    try {
      final jsonString = _prefs.getString(_monthlyHistoryKey);
      if (jsonString == null) {
        return <MonthlyHistorySnapshot>[];
      }

      final decoded = json.decode(jsonString);
      if (decoded is! List) {
        return <MonthlyHistorySnapshot>[];
      }

      final snapshots = <MonthlyHistorySnapshot>[];
      for (final data in decoded) {
        try {
          if (data is Map<String, dynamic>) {
            snapshots.add(MonthlyHistorySnapshot.fromJson(data));
          } else if (data is Map) {
            snapshots.add(
              MonthlyHistorySnapshot.fromJson(Map<String, dynamic>.from(data)),
            );
          }
        } catch (e) {
          debugPrint('Skipping invalid monthly history snapshot entry: $e');
        }
      }
      return snapshots;
    } catch (_) {
      return <MonthlyHistorySnapshot>[];
    }
  }

  Future<DateTime?> loadActiveFinanceMonth() async {
    try {
      final storedValue = _prefs.getString(_activeFinanceMonthKey);
      if (storedValue == null || storedValue.trim().isEmpty) {
        return null;
      }

      final parsed = DateTime.parse(storedValue);
      return DateTime(parsed.year, parsed.month);
    } catch (_) {
      return null;
    }
  }
}
