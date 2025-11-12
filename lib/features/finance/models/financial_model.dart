import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';

/// Manages the financial state of the application.
class FinanceModel extends ChangeNotifier {
  final LocalStorageService storageService;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  List<TransactionItem> _incomes = [];
  List<ExpenseItem> _expenses = [];
  List<SavingItem> _savings = [];
  // --- FIX: Add the list to hold deleted items ---
  List<DeletedItem> _deletedItems = [];

  FinanceModel({required this.storageService});

  // Public getters for UI to consume
  UnmodifiableListView<TransactionItem> get incomes => UnmodifiableListView(_incomes);
  UnmodifiableListView<ExpenseItem> get expenses => UnmodifiableListView(_expenses);
  UnmodifiableListView<SavingItem> get savings => UnmodifiableListView(_savings);
  UnmodifiableListView<DeletedItem> get deletedItems => UnmodifiableListView(_deletedItems);

  /// Loads all financial data from the local storage service.
  Future<void> loadAllData() async {

    _isLoading = true;
    notifyListeners();
    try{
      final allData = await storageService.loadData();
      _incomes = List<TransactionItem>.from(allData['incomes'] ?? []);
      _expenses = List<ExpenseItem>.from(allData['expenses'] ?? []);
      _savings = List<SavingItem>.from(allData['savings'] ?? []);
      // --- FIX: Load the 'recentlyDeleted' data from storage into our new list ---
      _deletedItems = List<DeletedItem>.from(allData['recentlyDeleted'] ?? []);
      //notifyListeners();
    } finally{
      _isLoading = false;
      notifyListeners();
    }

  }

  /// A private helper to save the entire state back to storage.
  Future<void> _saveAllData() async {
    try{
      await storageService.saveData(
          incomes: _incomes,
          expenses: _expenses,
          savings: _savings,
          // --- FIX: Pass the deleted items list to the save method ---
          recentlyDeleted: _deletedItems,
      );
    } catch(e){
      debugPrint('Error saving data: $e');
      } finally {
        notifyListeners();
    }
    notifyListeners();
  }

  // --- Methods to add items ---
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

  // --- Methods to delete items ---
  Future<void> deleteIncome(TransactionItem item) async {
    _incomes.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(item: item, category: Category.income, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  Future<void> deleteExpense(ExpenseItem item) async {
    _expenses.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(item: item, category: Category.expense, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  Future<void> deleteSaving(SavingItem item) async {
    _savings.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(item: item, category: Category.saving, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  /// --- FIX: Add the restoreItem method that ExpenseScreen uses ---
  /// Restores a deleted item back to its original list.
  Future<void> restoreItem(DeletedItem deletedItem) async {
    // Remove from the deleted list
    _deletedItems.removeWhere((item) => item.item.id == deletedItem.item.id);

    // Add back to the correct original list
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

    // Sort lists to maintain order
    _incomes.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _expenses.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _savings.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    await _saveAllData();
  }
}
