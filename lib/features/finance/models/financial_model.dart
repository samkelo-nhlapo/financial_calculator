// This file contains the main brain of our financial calculator, the `FinanceModel`.
// It's a `ChangeNotifier`, which means it can notify other parts of the app (like the UI)
// whenever the data changes, so everything can update automatically.
import 'dart:collection';

import 'package:financial_calculator/core/services/app_review_service.dart';
import 'package:flutter/material.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/services/finance_service.dart';

class FinanceModel extends ChangeNotifier {
  final LocalStorageService storageService; // For saving and loading data.
  final AppReviewService reviewService; // For asking the user to rate the app.
  final FinanceService _financeService = FinanceService();

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  List<TransactionItem> _incomes = [];
  List<ExpenseItem> _expenses = [];
  List<SavingItem> _savings = [];
  List<DeletedItem> _deletedItems = [];

  FinanceModel({
    required this.storageService,
    required this.reviewService,
  });

  UnmodifiableListView<TransactionItem> get incomes =>
      UnmodifiableListView(_incomes);
  UnmodifiableListView<ExpenseItem> get expenses =>
      UnmodifiableListView(_expenses);
  UnmodifiableListView<SavingItem> get savings =>
      UnmodifiableListView(_savings);
  UnmodifiableListView<DeletedItem> get deletedItems =>
      UnmodifiableListView(_deletedItems);
  double get totalIncome => _financeService.calculateTotal(_incomes);
  double get totalExpenses =>
      _financeService.calculateTotalMonthlyExpenses(_expenses);
  double get totalSavings =>
      _financeService.calculateTotalMonthlySavings(_savings);
  double get disposableIncome => _financeService.calculateDisposableIncome(
        totalIncome: totalIncome,
        totalMonthlyExpenses: totalExpenses,
        totalMonthlySavings: totalSavings,
      );

  Future<void> loadAllData() async {
    _isLoading = true;
    notifyListeners();
    try {
      final allData = await storageService.loadData();
      _incomes = _deserializeList(allData['incomes'], TransactionItem.fromJson);
      _expenses = _deserializeList(allData['expenses'], ExpenseItem.fromJson);
      _savings = _deserializeList(allData['savings'], SavingItem.fromJson);
      _deletedItems = _deserializeList(
        allData['recentlyDeleted'],
        DeletedItem.fromJson,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveAllData({bool requestReview = true}) async {
    try {
      await storageService.saveData(
        incomes: _incomes,
        expenses: _expenses,
        savings: _savings,
        recentlyDeleted: _deletedItems,
      );
      if (requestReview) {
        await reviewService.incrementAndRequestReview();
      }
    } catch (e) {
      debugPrint('Error saving data: $e');
    } finally {
      notifyListeners();
    }
  }

  Future<void> addIncome(TransactionItem item) async {
    _incomes.add(item);
    await _saveAllData();
  }

  Future<void> addExpense(ExpenseItem item) async {
    _expenses.add(item);
    await _saveAllData();
  }

  Future<void> addSaving(SavingItem item) async {
    _savings.add(item);
    await _saveAllData();
  }

  Future<void> deleteIncome(TransactionItem item) async {
    _incomes.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(
        item: item, category: Category.income, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  Future<void> deleteExpense(ExpenseItem item) async {
    _expenses.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(
        item: item, category: Category.expense, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  Future<void> deleteSaving(SavingItem item) async {
    _savings.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(
        item: item, category: Category.saving, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  Future<void> updateItem(FinancialItem oldItem, FinancialItem newItem) async {
    if (newItem is TransactionItem) {
      final index = _incomes.indexWhere((i) => i.id == oldItem.id);
      if (index != -1) {
        _incomes[index] = newItem;
      }
    } else if (newItem is ExpenseItem) {
      final index = _expenses.indexWhere((e) => e.id == oldItem.id);
      if (index != -1) {
        _expenses[index] = newItem;
      }
    } else if (newItem is SavingItem) {
      final index = _savings.indexWhere((s) => s.id == oldItem.id);
      if (index != -1) {
        _savings[index] = newItem;
      }
    }

    await _saveAllData();
  }

  Future<void> restoreItem(DeletedItem deletedItem) async {
    _deletedItems.removeWhere((item) => item.item.id == deletedItem.item.id);

    switch (deletedItem.category) {
      case Category.income:
        _incomes.add(deletedItem.item as TransactionItem);
        break;
      case Category.expense:
        _expenses.add(deletedItem.item as ExpenseItem);
        break;
      case Category.saving:
        _savings.add(deletedItem.item as SavingItem);
        break;
    }

    _incomes.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _expenses.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _savings.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    await _saveAllData();
  }

  Future<void> replaceAllData({
    required List<TransactionItem> incomes,
    required List<ExpenseItem> expenses,
    required List<SavingItem> savings,
    required List<DeletedItem> deletedItems,
  }) async {
    _incomes = List<TransactionItem>.from(incomes)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _expenses = List<ExpenseItem>.from(expenses)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _savings = List<SavingItem>.from(savings)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _deletedItems = List<DeletedItem>.from(deletedItems)
      ..sort((a, b) => a.deletedAt.compareTo(b.deletedAt));

    await _saveAllData(requestReview: false);
  }

  List<T> _deserializeList<T>(
    dynamic rawItems,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (rawItems is! Iterable) {
      return <T>[];
    }

    final items = <T>[];
    for (final rawItem in rawItems) {
      try {
        if (rawItem is T) {
          items.add(rawItem);
        } else if (rawItem is Map<String, dynamic>) {
          items.add(fromJson(rawItem));
        } else if (rawItem is Map) {
          items.add(fromJson(Map<String, dynamic>.from(rawItem)));
        }
      } catch (e) {
        debugPrint('Skipping invalid $T entry: $e');
      }
    }
    return items;
  }
}
