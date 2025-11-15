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

class FinanceModel extends ChangeNotifier {
  // These are the helper services our model depends on.
  final LocalStorageService storageService; // For saving and loading data.
  final AppReviewService reviewService; // For asking the user to rate the app.

  // This flag tells us if we're currently loading data, so the UI can show a spinner.
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  // These private lists hold all our app's data.
  List<TransactionItem> _incomes = [];
  List<ExpenseItem> _expenses = [];
  List<SavingItem> _savings = [];
  List<DeletedItem> _deletedItems = [];

  // The constructor, where we receive the services we need.
  FinanceModel({
    required this.storageService,
    required this.reviewService,
  });

  // These are the public, read-only versions of our data lists.
  // Using `UnmodifiableListView` is a safety measure: it prevents other parts
  // of the app from changing the lists directly. They *must* use the methods
  // below (like `addIncome`, `deleteExpense`, etc.) to make changes.
  UnmodifiableListView<TransactionItem> get incomes => UnmodifiableListView(_incomes);
  UnmodifiableListView<ExpenseItem> get expenses => UnmodifiableListView(_expenses);
  UnmodifiableListView<SavingItem> get savings => UnmodifiableListView(_savings);
  UnmodifiableListView<DeletedItem> get deletedItems => UnmodifiableListView(_deletedItems);

  // Loads all the data from the phone's storage when the app starts up.
  Future<void> loadAllData() async {
    _isLoading = true;
    notifyListeners(); // Tell the UI we're starting to load.
    try {
      final allData = await storageService.loadData();
      // We fill our lists with the data we loaded from storage.
      _incomes = List<TransactionItem>.from(allData['incomes'] ?? []);
      _expenses = List<ExpenseItem>.from(allData['expenses'] ?? []);
      _savings = List<SavingItem>.from(allData['savings'] ?? []);
      _deletedItems = List<DeletedItem>.from(allData['recentlyDeleted'] ?? []);
    } finally {
      _isLoading = false;
      notifyListeners(); // Tell the UI we're done loading.
    }
  }

  // A private helper method to save all the current data to the phone's storage.
  Future<void> _saveAllData() async {
    try {
      await storageService.saveData(
        incomes: _incomes,
        expenses: _expenses,
        savings: _savings,
        recentlyDeleted: _deletedItems,
      );
      // After we save, we'll ping the review service. It keeps track of how many
      // times the user has done something and will ask for a review when the time is right.
      await reviewService.incrementAndRequestReview();
    } catch (e) {
      // If something goes wrong during saving, we print an error.
      debugPrint('Error saving data: $e');
    } finally {
      // No matter what, we notify listeners to make sure the UI is up-to-date.
      notifyListeners();
    }
  }

  // Adds a new income item to the list and saves the data.
  Future<void> addIncome(TransactionItem item) async {
    _incomes.add(item);
    await _saveAllData();
  }

  // Adds a new expense item to the list and saves the data.
  Future<void> addExpense(ExpenseItem item) async {
    _expenses.add(item);
    await _saveAllData();
  }

  // Adds a new saving item to the list and saves the data.
  Future<void> addSaving(SavingItem item) async {
    _savings.add(item);
    await _saveAllData();
  }

  // "Deletes" an income item. Instead of removing it completely, we move it
  // to the `_deletedItems` list. This lets us have an "undo" or history feature.
  Future<void> deleteIncome(TransactionItem item) async {
    _incomes.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(item: item, category: Category.income, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  // Deletes an expense by moving it to the deleted items list.
  Future<void> deleteExpense(ExpenseItem item) async {
    _expenses.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(item: item, category: Category.expense, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  // Deletes a saving by moving it to the deleted items list.
  Future<void> deleteSaving(SavingItem item) async {
    _savings.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(item: item, category: Category.saving, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  // Updates an existing item in one of the lists.
  Future<void> updateItem(FinancialItem oldItem, FinancialItem newItem) async {
    // We check what type of item we're updating...
    if (newItem is TransactionItem) {
      final index = _incomes.indexWhere((i) => i.id == oldItem.id);
      if (index != -1) {
        // ...and replace the old one with the new one.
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

    await _saveAllData(); // And of course, save the changes.
  }

  // This is our "undo" function. It moves an item from the deleted list back to its original list.
  Future<void> restoreItem(DeletedItem deletedItem) async {
    _deletedItems.removeWhere((item) => item.item.id == deletedItem.item.id);

    // We use the item's original category to know where to put it back.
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

    // After restoring, we re-sort the lists by date to keep them in order.
    _incomes.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _expenses.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _savings.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    await _saveAllData();
  }
}
