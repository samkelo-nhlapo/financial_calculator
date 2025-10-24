// lib/core/services/local_storage_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/finance/models/transaction_item.dart';
import '../../features/finance/models/expense_item.dart';
import '../../features/finance/models/saving_item.dart';
import '../../features/finance/models/deleted_item.dart';
import '../../features/finance/models/category.dart';

class LocalStorageService {
  // ... (Paste the entire LocalStorageService class here) ...
  static const String _incomesKey = 'incomes';
  static const String _expensesKey = 'expenses';
  static const String _savingsKey = 'savings';
  static const String _recentlyDeletedKey = 'recentlyDeleted';

  Future<void> saveData({
    required List<TransactionItem> incomes,
    required List<ExpenseItem> expenses,
    required List<SavingItem> savings,
    required List<DeletedItem> recentlyDeleted,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_incomesKey, jsonEncode(incomes.map((item) => item.toJson()).toList()));
    await prefs.setString(_expensesKey, jsonEncode(expenses.map((item) => item.toJson()).toList()));
    await prefs.setString(_savingsKey, jsonEncode(savings.map((item) => item.toJson()).toList()));
    final recentlyDeletedJson = jsonEncode(recentlyDeleted.map((deleted) {
      dynamic itemJson;
      if (deleted.item is TransactionItem) {
        itemJson = (deleted.item as TransactionItem).toJson();
      } else if (deleted.item is ExpenseItem) {
        itemJson = (deleted.item as ExpenseItem).toJson();
      } else if (deleted.item is SavingItem) {
        itemJson = (deleted.item as SavingItem).toJson();
      }
      return {'category': deleted.category.index, 'item': itemJson};
    }).toList());
    await prefs.setString(_recentlyDeletedKey, recentlyDeletedJson);
  }

  Future<Map<String, List<dynamic>>> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final incomesJson = prefs.getString(_incomesKey);
    final expensesJson = prefs.getString(_expensesKey);
    final savingsJson = prefs.getString(_savingsKey);
    final recentlyDeletedJson = prefs.getString(_recentlyDeletedKey);
    final List<TransactionItem> incomes = incomesJson != null ? (jsonDecode(incomesJson) as List).map((i) => TransactionItem.fromJson(i)).toList() : [];
    final List<ExpenseItem> expenses = expensesJson != null ? (jsonDecode(expensesJson) as List).map((i) => ExpenseItem.fromJson(i)).toList() : [];
    final List<SavingItem> savings = savingsJson != null ? (jsonDecode(savingsJson) as List).map((i) => SavingItem.fromJson(i)).toList() : [];
    final List<DeletedItem> recentlyDeleted = [];
    if (recentlyDeletedJson != null) {
      final List<dynamic> decodedList = jsonDecode(recentlyDeletedJson);
      for (var map in decodedList) {
        Category category = Category.values[map['category']];
        Object item;
        switch (category) {
          case Category.income:
            item = TransactionItem.fromJson(map['item']);
            break;
          case Category.expense:
            item = ExpenseItem.fromJson(map['item']);
            break;
          case Category.saving:
            item = SavingItem.fromJson(map['item']);
            break;
        }
        recentlyDeleted.add(DeletedItem(item: item, category: category));
      }
    }
    return {'incomes': incomes, 'expenses': expenses, 'savings': savings, 'recentlyDeleted': recentlyDeleted};
  }
}
