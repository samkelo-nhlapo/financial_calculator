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
import 'package:financial_calculator/features/finance/models/monthly_history.dart';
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
  List<MonthlyHistorySnapshot> _monthlyHistorySnapshots = [];
  DateTime _activeFinanceMonth = DateTime(DateTime.now().year, DateTime.now().month);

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
  UnmodifiableListView<MonthlyHistorySnapshot> get monthlyHistorySnapshots =>
      UnmodifiableListView(_monthlyHistorySnapshots);
  DateTime get activeFinanceMonth => _activeFinanceMonth;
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

  List<DateTime> get availableHistoryMonths {
    final currentMonth = _activeFinanceMonth;
    final earliestMonth = _earliestHistoryMonth();

    if (earliestMonth == null || earliestMonth.isAfter(currentMonth)) {
      return <DateTime>[currentMonth];
    }

    final months = <DateTime>[];
    var cursor = earliestMonth;
    while (!cursor.isAfter(currentMonth)) {
      months.add(cursor);
      cursor = _addMonths(cursor, 1);
    }
    return months;
  }

  MonthlyHistorySnapshot monthlyHistoryFor(DateTime month) {
    final monthStart = _monthStart(month);
    final currentMonth = _activeFinanceMonth;
    if (monthStart.isBefore(currentMonth)) {
      final storedSnapshot = _snapshotForMonth(monthStart);
      if (storedSnapshot != null) {
        return storedSnapshot;
      }
    }

    return _buildProjectedMonthlyHistorySnapshot(monthStart);
  }

  MonthlyHistorySnapshot _buildProjectedMonthlyHistorySnapshot(DateTime month) {
    final monthStart = _monthStart(month);
    final monthEnd = _monthEnd(monthStart);
    final entries = <MonthlyHistoryEntry>[];

    for (final income in _incomes) {
      _addIncomeHistoryEntries(
        entries,
        item: income,
        monthStart: monthStart,
        monthEnd: monthEnd,
      );
    }

    for (final expense in _expenses) {
      _addExpenseHistoryEntries(
        entries,
        item: expense,
        monthStart: monthStart,
        monthEnd: monthEnd,
      );
    }

    for (final saving in _savings) {
      _addSavingHistoryEntries(
        entries,
        item: saving,
        monthStart: monthStart,
        monthEnd: monthEnd,
      );
    }

    for (final deletedItem in _deletedItems) {
      switch (deletedItem.category) {
        case Category.income:
          _addIncomeHistoryEntries(
            entries,
            item: deletedItem.item as TransactionItem,
            monthStart: monthStart,
            monthEnd: monthEnd,
            endsAt: deletedItem.deletedAt,
          );
          break;
        case Category.expense:
          _addExpenseHistoryEntries(
            entries,
            item: deletedItem.item as ExpenseItem,
            monthStart: monthStart,
            monthEnd: monthEnd,
            endsAt: deletedItem.deletedAt,
          );
          break;
        case Category.saving:
          _addSavingHistoryEntries(
            entries,
            item: deletedItem.item as SavingItem,
            monthStart: monthStart,
            monthEnd: monthEnd,
            endsAt: deletedItem.deletedAt,
          );
          break;
      }
    }

    return MonthlyHistorySnapshot(
      month: monthStart,
      entries: entries,
    );
  }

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
      final storedActiveFinanceMonth =
          await storageService.loadActiveFinanceMonth();
      _activeFinanceMonth = _resolveActiveFinanceMonth(storedActiveFinanceMonth);
      _monthlyHistorySnapshots =
          await storageService.loadMonthlyHistorySnapshots();
      final shouldPersistActiveFinanceMonth =
          storedActiveFinanceMonth == null ||
          !_isSameMonth(storedActiveFinanceMonth, _activeFinanceMonth);
      if (_sealCompletedHistoryIfNeeded()) {
        await storageService.saveMonthlyHistorySnapshots(_monthlyHistorySnapshots);
      }
      if (shouldPersistActiveFinanceMonth) {
        await storageService.saveActiveFinanceMonth(_activeFinanceMonth);
      }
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
      await storageService.saveMonthlyHistorySnapshots(_monthlyHistorySnapshots);
      await storageService.saveActiveFinanceMonth(_activeFinanceMonth);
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
    _sealCompletedHistoryIfNeeded();
    _incomes.add(item);
    await _saveAllData();
  }

  Future<void> addExpense(ExpenseItem item) async {
    _sealCompletedHistoryIfNeeded();
    _expenses.add(item);
    await _saveAllData();
  }

  Future<void> addSaving(SavingItem item) async {
    _sealCompletedHistoryIfNeeded();
    _savings.add(item);
    await _saveAllData();
  }

  Future<void> deleteIncome(TransactionItem item) async {
    _sealCompletedHistoryIfNeeded();
    _incomes.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(
        item: item, category: Category.income, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  Future<void> deleteExpense(ExpenseItem item) async {
    _sealCompletedHistoryIfNeeded();
    _expenses.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(
        item: item, category: Category.expense, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  Future<void> deleteSaving(SavingItem item) async {
    _sealCompletedHistoryIfNeeded();
    _savings.removeWhere((i) => i.id == item.id);
    _deletedItems.add(DeletedItem(
        item: item, category: Category.saving, deletedAt: DateTime.now()));
    await _saveAllData();
  }

  Future<void> updateItem(FinancialItem oldItem, FinancialItem newItem) async {
    _sealCompletedHistoryIfNeeded();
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
    _sealCompletedHistoryIfNeeded();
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

  Future<MonthlyHistorySnapshot> closeActiveMonth() async {
    _sealCompletedHistoryIfNeeded();

    final monthToClose = _activeFinanceMonth;
    final existingSnapshot = _snapshotForMonth(monthToClose);
    final snapshot =
        existingSnapshot ?? _buildProjectedMonthlyHistorySnapshot(monthToClose);

    if (existingSnapshot == null) {
      _monthlyHistorySnapshots.add(snapshot);
      _monthlyHistorySnapshots.sort((a, b) => a.month.compareTo(b.month));
    }

    _activeFinanceMonth = _addMonths(monthToClose, 1);
    await _saveAllData(requestReview: false);
    return snapshot;
  }

  Future<void> replaceAllData({
    required List<TransactionItem> incomes,
    required List<ExpenseItem> expenses,
    required List<SavingItem> savings,
    required List<DeletedItem> deletedItems,
    List<MonthlyHistorySnapshot> monthlyHistorySnapshots = const [],
    DateTime? activeFinanceMonth,
  }) async {
    _incomes = List<TransactionItem>.from(incomes)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _expenses = List<ExpenseItem>.from(expenses)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _savings = List<SavingItem>.from(savings)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _deletedItems = List<DeletedItem>.from(deletedItems)
      ..sort((a, b) => a.deletedAt.compareTo(b.deletedAt));
    _monthlyHistorySnapshots =
        List<MonthlyHistorySnapshot>.from(monthlyHistorySnapshots)
          ..sort((a, b) => a.month.compareTo(b.month));
    _activeFinanceMonth = _resolveActiveFinanceMonth(activeFinanceMonth);
    _sealCompletedHistoryIfNeeded();

    await _saveAllData(requestReview: false);
  }

  DateTime? _earliestHistoryMonth() {
    final startDates = <DateTime>[
      ..._monthlyHistorySnapshots.map((snapshot) => snapshot.month),
      ..._incomes.map((item) => _incomeStartDate(item)),
      ..._expenses.map((item) => _expenseStartDate(item)),
      ..._savings.map((item) => _savingStartDate(item)),
      for (final deletedItem in _deletedItems) _deletedItemStartDate(deletedItem),
    ];

    if (startDates.isEmpty) {
      return null;
    }

    startDates.sort((a, b) => a.compareTo(b));
    return _monthStart(startDates.first);
  }

  DateTime? _earliestSealableMonth() {
    final startDates = <DateTime>[
      ..._incomes.map((item) => _incomeStartDate(item)),
      ..._expenses.map((item) => _expenseStartDate(item)),
      ..._savings.map((item) => _savingStartDate(item)),
      for (final deletedItem in _deletedItems) _deletedItemStartDate(deletedItem),
    ];

    if (startDates.isEmpty) {
      return null;
    }

    startDates.sort((a, b) => a.compareTo(b));
    return _monthStart(startDates.first);
  }

  bool _sealCompletedHistoryIfNeeded() {
    final currentMonth = _monthStart(DateTime.now());
    final earliestMonth = _earliestSealableMonth();
    if (earliestMonth == null || !earliestMonth.isBefore(currentMonth)) {
      return false;
    }

    var changed = false;
    var cursor = earliestMonth;
    while (cursor.isBefore(currentMonth)) {
      if (_snapshotForMonth(cursor) == null) {
        final snapshot = _buildProjectedMonthlyHistorySnapshot(cursor);
        if (!snapshot.isEmpty) {
          _monthlyHistorySnapshots.add(snapshot);
          changed = true;
        }
      }
      cursor = _addMonths(cursor, 1);
    }

    if (changed) {
      _monthlyHistorySnapshots.sort((a, b) => a.month.compareTo(b.month));
    }

    return changed;
  }

  MonthlyHistorySnapshot? _snapshotForMonth(DateTime month) {
    for (final snapshot in _monthlyHistorySnapshots) {
      if (snapshot.month.year == month.year && snapshot.month.month == month.month) {
        return snapshot;
      }
    }
    return null;
  }

  DateTime _deletedItemStartDate(DeletedItem deletedItem) {
    switch (deletedItem.category) {
      case Category.income:
        return _incomeStartDate(deletedItem.item as TransactionItem);
      case Category.expense:
        return _expenseStartDate(deletedItem.item as ExpenseItem);
      case Category.saving:
        return _savingStartDate(deletedItem.item as SavingItem);
    }
  }

  DateTime _incomeStartDate(TransactionItem item) {
    return _normalizeHistoryDate(item.incomeDate ?? item.createdAt);
  }

  DateTime _expenseStartDate(ExpenseItem item) {
    return _normalizeHistoryDate(item.createdAt);
  }

  DateTime _savingStartDate(SavingItem item) {
    return _normalizeHistoryDate(item.createdAt);
  }

  DateTime _normalizeHistoryDate(DateTime value) {
    if (value.hour == 0 &&
        value.minute == 0 &&
        value.second == 0 &&
        value.millisecond == 0 &&
        value.microsecond == 0) {
      return DateTime(value.year, value.month, value.day, 9);
    }
    return value;
  }

  void _addIncomeHistoryEntries(
    List<MonthlyHistoryEntry> entries, {
    required TransactionItem item,
    required DateTime monthStart,
    required DateTime monthEnd,
    DateTime? endsAt,
  }) {
    final startDate = _incomeStartDate(item);
    final isRecurring = item.frequency != IncomeFrequency.none;

    switch (item.frequency) {
      case IncomeFrequency.none:
        _addSingleOccurrence(
          entries,
          itemId: item.id,
          category: MonthlyHistoryCategory.income,
          name: item.name,
          icon: item.icon,
          amount: item.amount,
          occurrence: startDate,
          isRecurring: false,
          monthStart: monthStart,
          monthEnd: monthEnd,
          endsAt: endsAt,
        );
        break;
      case IncomeFrequency.daily:
        _addDailyOccurrences(
          entries,
          itemId: item.id,
          category: MonthlyHistoryCategory.income,
          name: item.name,
          icon: item.icon,
          amount: item.amount,
          startDate: startDate,
          monthStart: monthStart,
          monthEnd: monthEnd,
          endsAt: endsAt,
          isRecurring: isRecurring,
        );
        break;
      case IncomeFrequency.weekly:
        _addWeeklyOccurrences(
          entries,
          itemId: item.id,
          category: MonthlyHistoryCategory.income,
          name: item.name,
          icon: item.icon,
          amount: item.amount,
          startDate: startDate,
          monthStart: monthStart,
          monthEnd: monthEnd,
          endsAt: endsAt,
          isRecurring: isRecurring,
        );
        break;
      case IncomeFrequency.monthly:
        _addMonthlyOccurrence(
          entries,
          itemId: item.id,
          category: MonthlyHistoryCategory.income,
          name: item.name,
          icon: item.icon,
          amount: item.amount,
          startDate: startDate,
          monthStart: monthStart,
          monthEnd: monthEnd,
          endsAt: endsAt,
          isRecurring: isRecurring,
        );
        break;
    }
  }

  void _addExpenseHistoryEntries(
    List<MonthlyHistoryEntry> entries, {
    required ExpenseItem item,
    required DateTime monthStart,
    required DateTime monthEnd,
    DateTime? endsAt,
  }) {
    final startDate = _expenseStartDate(item);

    switch (item.paymentFrequency) {
      case PaymentFrequency.daily:
        _addDailyOccurrences(
          entries,
          itemId: item.id,
          category: MonthlyHistoryCategory.expense,
          name: item.name,
          icon: item.displayIcon,
          amount: item.monthlyPayment,
          startDate: startDate,
          monthStart: monthStart,
          monthEnd: monthEnd,
          endsAt: endsAt,
          isRecurring: true,
        );
        break;
      case PaymentFrequency.weekly:
        _addWeeklyOccurrences(
          entries,
          itemId: item.id,
          category: MonthlyHistoryCategory.expense,
          name: item.name,
          icon: item.displayIcon,
          amount: item.monthlyPayment,
          startDate: startDate,
          monthStart: monthStart,
          monthEnd: monthEnd,
          endsAt: endsAt,
          isRecurring: true,
        );
        break;
      case PaymentFrequency.monthly:
        _addMonthlyOccurrence(
          entries,
          itemId: item.id,
          category: MonthlyHistoryCategory.expense,
          name: item.name,
          icon: item.displayIcon,
          amount: item.monthlyPayment,
          startDate: startDate,
          monthStart: monthStart,
          monthEnd: monthEnd,
          endsAt: endsAt,
          isRecurring: true,
        );
        break;
    }
  }

  void _addSavingHistoryEntries(
    List<MonthlyHistoryEntry> entries, {
    required SavingItem item,
    required DateTime monthStart,
    required DateTime monthEnd,
    DateTime? endsAt,
  }) {
    _addMonthlyOccurrence(
      entries,
      itemId: item.id,
      category: MonthlyHistoryCategory.saving,
      name: item.name,
      icon: item.icon,
      amount: item.monthlyContribution,
      startDate: _savingStartDate(item),
      monthStart: monthStart,
      monthEnd: monthEnd,
      endsAt: endsAt,
      isRecurring: true,
    );
  }

  void _addSingleOccurrence(
    List<MonthlyHistoryEntry> entries, {
    required String itemId,
    required MonthlyHistoryCategory category,
    required String name,
    required IconData icon,
    required double amount,
    required DateTime occurrence,
    required bool isRecurring,
    required DateTime monthStart,
    required DateTime monthEnd,
    DateTime? endsAt,
  }) {
    if (!_isWithinMonth(
      occurrence,
      monthStart: monthStart,
      monthEnd: monthEnd,
      endsAt: endsAt,
    )) {
      return;
    }

    entries.add(
      MonthlyHistoryEntry(
        itemId: itemId,
        category: category,
        name: name,
        icon: icon,
        amount: amount,
        occursOn: occurrence,
        isRecurring: isRecurring,
      ),
    );
  }

  void _addDailyOccurrences(
    List<MonthlyHistoryEntry> entries, {
    required String itemId,
    required MonthlyHistoryCategory category,
    required String name,
    required IconData icon,
    required double amount,
    required DateTime startDate,
    required DateTime monthStart,
    required DateTime monthEnd,
    required bool isRecurring,
    DateTime? endsAt,
  }) {
    var occurrence = startDate;

    if (occurrence.isBefore(monthStart)) {
      occurrence = occurrence.add(
        Duration(days: monthStart.difference(occurrence).inDays),
      );
      while (occurrence.isBefore(monthStart)) {
        occurrence = occurrence.add(const Duration(days: 1));
      }
    }

    while (!occurrence.isAfter(monthEnd)) {
      if (endsAt != null && occurrence.isAfter(endsAt)) {
        break;
      }

      if (!occurrence.isBefore(startDate)) {
        entries.add(
          MonthlyHistoryEntry(
            itemId: itemId,
            category: category,
            name: name,
            icon: icon,
            amount: amount,
            occursOn: occurrence,
            isRecurring: isRecurring,
          ),
        );
      }

      occurrence = occurrence.add(const Duration(days: 1));
    }
  }

  void _addWeeklyOccurrences(
    List<MonthlyHistoryEntry> entries, {
    required String itemId,
    required MonthlyHistoryCategory category,
    required String name,
    required IconData icon,
    required double amount,
    required DateTime startDate,
    required DateTime monthStart,
    required DateTime monthEnd,
    required bool isRecurring,
    DateTime? endsAt,
  }) {
    var occurrence = startDate;

    if (occurrence.isBefore(monthStart)) {
      final daysBetween = monthStart.difference(occurrence).inDays;
      occurrence = occurrence.add(Duration(days: (daysBetween ~/ 7) * 7));
      while (occurrence.isBefore(monthStart)) {
        occurrence = occurrence.add(const Duration(days: 7));
      }
    }

    while (!occurrence.isAfter(monthEnd)) {
      if (endsAt != null && occurrence.isAfter(endsAt)) {
        break;
      }

      if (!occurrence.isBefore(startDate)) {
        entries.add(
          MonthlyHistoryEntry(
            itemId: itemId,
            category: category,
            name: name,
            icon: icon,
            amount: amount,
            occursOn: occurrence,
            isRecurring: isRecurring,
          ),
        );
      }

      occurrence = occurrence.add(const Duration(days: 7));
    }
  }

  void _addMonthlyOccurrence(
    List<MonthlyHistoryEntry> entries, {
    required String itemId,
    required MonthlyHistoryCategory category,
    required String name,
    required IconData icon,
    required double amount,
    required DateTime startDate,
    required DateTime monthStart,
    required DateTime monthEnd,
    required bool isRecurring,
    DateTime? endsAt,
  }) {
    final daysInMonth = DateUtils.getDaysInMonth(
      monthStart.year,
      monthStart.month,
    );
    final day = startDate.day.clamp(1, daysInMonth);
    final occurrence = DateTime(
      monthStart.year,
      monthStart.month,
      day,
      startDate.hour,
      startDate.minute,
      startDate.second,
      startDate.millisecond,
      startDate.microsecond,
    );

    if (_isWithinMonth(
      occurrence,
      monthStart: monthStart,
      monthEnd: monthEnd,
      endsAt: endsAt,
    ) &&
        !occurrence.isBefore(startDate)) {
      entries.add(
        MonthlyHistoryEntry(
          itemId: itemId,
          category: category,
          name: name,
          icon: icon,
          amount: amount,
          occursOn: occurrence,
          isRecurring: isRecurring,
        ),
      );
    }
  }

  bool _isWithinMonth(
    DateTime occurrence, {
    required DateTime monthStart,
    required DateTime monthEnd,
    DateTime? endsAt,
  }) {
    if (occurrence.isBefore(monthStart) || occurrence.isAfter(monthEnd)) {
      return false;
    }

    if (endsAt != null && occurrence.isAfter(endsAt)) {
      return false;
    }

    return true;
  }

  DateTime _resolveActiveFinanceMonth(DateTime? storedMonth) {
    final calendarMonth = _monthStart(DateTime.now());
    if (storedMonth == null) {
      return calendarMonth;
    }

    final normalizedMonth = _monthStart(storedMonth);
    if (normalizedMonth.isBefore(calendarMonth)) {
      return calendarMonth;
    }

    return normalizedMonth;
  }

  bool _isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  DateTime _monthStart(DateTime value) {
    return DateTime(value.year, value.month);
  }

  DateTime _monthEnd(DateTime monthStart) {
    final lastDay = DateUtils.getDaysInMonth(monthStart.year, monthStart.month);
    return DateTime(
      monthStart.year,
      monthStart.month,
      lastDay,
      23,
      59,
      59,
      999,
      999,
    );
  }

  DateTime _addMonths(DateTime value, int months) {
    return DateTime(value.year, value.month + months);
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
