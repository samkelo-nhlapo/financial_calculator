// This service handles saving and loading all the app's financial data
// to the device's local storage. It's like the app's memory.
import 'dart:convert';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  // We use SharedPreferences to store simple key-value data.
  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  // These are the keys we use to save and retrieve our data lists.
  // Using constants like this helps avoid typos.
  static const _incomesKey = 'incomes';
  static const _expensesKey = 'expenses';
  static const _savingsKey = 'savings';
  static const _deletedKey = 'recentlyDeleted';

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

  // This function loads all the data from the device's storage.
  Future<Map<String, List<dynamic>>> loadData() async {
    // A helper function to read a JSON string from storage and turn it back into a list of items.
    List<T> decodeList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
      try {
        // Get the saved string for the given key.
        final jsonString = _prefs.getString(key);
        if (jsonString != null) {
          // If we found a string, decode it from JSON into a List.
          final decoded = json.decode(jsonString) as List;
          // Then, for each item in the list, use the provided `fromJson` function
          // to turn the map back into a proper object (like TransactionItem).
          return decoded.map((data) => fromJson(data)).toList();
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
}