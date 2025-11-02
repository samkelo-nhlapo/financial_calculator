// lib/core/services/local_storage_service.dart

import 'dart:convert';
//import 'package:flutter/material.dart'; // Needed for IconData serialization
import 'package:shared_preferences/shared_preferences.dart';

// Import all the models the service needs to know about for serialization
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';

class LocalStorageService {
  static const _incomesKey = 'incomes';
  static const _expensesKey = 'expenses';
  static const _savingsKey = 'savings';
  static const _deletedKey = 'recentlyDeleted';

  // Your saveData method is likely correct, as the test for it passed.
  Future<void> saveData({
    required List<TransactionItem> incomes,
    required List<ExpenseItem> expenses,
    required List<SavingItem> savings,
    required List<DeletedItem> recentlyDeleted,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    // Helper to serialize lists of objects that have a toJson method
    String encodeList(List<dynamic> list) => json.encode(list.map((item) => item.toJson()).toList());

    await prefs.setString(_incomesKey, encodeList(incomes));
    await prefs.setString(_expensesKey, encodeList(expenses));
    await prefs.setString(_savingsKey, encodeList(savings));
    await prefs.setString(_deletedKey, encodeList(recentlyDeleted));
  }

  // Your loadData method is the one that needs fixing.
  Future<Map<String, List<dynamic>>> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    // SOLUTION: Wrap each jsonDecode call in a try-catch block.
    // If decoding fails, default to an empty list.

    List<TransactionItem> incomes = [];
    try {
      final incomesJson = prefs.getString(_incomesKey);
      if (incomesJson != null) {
        incomes = (json.decode(incomesJson) as List)
            .map((data) => TransactionItem.fromJson(data))
            .toList();
      }
    } catch (e) {
      // Malformed JSON, default to empty list.
      incomes = [];
    }

    List<ExpenseItem> expenses = [];
    try {
      final expensesJson = prefs.getString(_expensesKey);
      if (expensesJson != null) {
        expenses = (json.decode(expensesJson) as List)
            .map((data) => ExpenseItem.fromJson(data))
            .toList();
      }
    } catch (e) {
      expenses = [];
    }

    List<SavingItem> savings = [];
    try {
      final savingsJson = prefs.getString(_savingsKey);
      if (savingsJson != null) {
        savings = (json.decode(savingsJson) as List)
            .map((data) => SavingItem.fromJson(data))
            .toList();
      }
    } catch (e) {
      savings = [];
    }

    List<DeletedItem> recentlyDeleted = [];
    try {
      final deletedJson = prefs.getString(_deletedKey);
      if (deletedJson != null) {
        recentlyDeleted = (json.decode(deletedJson) as List)
            .map((data) => DeletedItem.fromJson(data))
            .toList();
      }
    } catch (e) {
      recentlyDeleted = [];
    }

    return {
      'incomes': incomes,
      'expenses': expenses,
      'savings': savings,
      'recentlyDeleted': recentlyDeleted,
    };
  }
}