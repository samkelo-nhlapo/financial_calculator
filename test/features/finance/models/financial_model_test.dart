import 'package:financial_calculator/core/services/app_review_service.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/features/finance/models/monthly_history.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'financial_model_test.mocks.dart';

@GenerateMocks([LocalStorageService, AppReviewService])
void main() {
  late MockLocalStorageService mockStorageService;
  late MockAppReviewService mockAppReviewService;
  late FinanceModel financeModel;

  setUp(() {
    mockStorageService = MockLocalStorageService();
    mockAppReviewService = MockAppReviewService();

    financeModel = FinanceModel(
      storageService: mockStorageService,
      reviewService: mockAppReviewService,
    );

    when(mockAppReviewService.incrementAndRequestReview()).thenAnswer((_) async {});
    when(mockStorageService.loadMonthlyHistorySnapshots())
        .thenAnswer((_) async => <MonthlyHistorySnapshot>[]);
    when(mockStorageService.saveMonthlyHistorySnapshots(any))
        .thenAnswer((_) async {});
    when(mockStorageService.loadActiveFinanceMonth()).thenAnswer((_) async => null);
    when(mockStorageService.saveActiveFinanceMonth(any))
        .thenAnswer((_) async {});
  });

  final sampleExpense = ExpenseItem(
    id: 'expense1',
    name: 'Groceries',
    monthlyPayment: 300,
    icon: Icons.shopping_cart,
    createdAt: DateTime(2024, 1, 1),
  );
  final recurringIncome = TransactionItem(
    id: 'income1',
    name: 'Salary',
    amount: 5000,
    icon: Icons.attach_money,
    createdAt: DateTime(2026, 1, 1, 9),
    frequency: IncomeFrequency.monthly,
    incomeDate: DateTime(2026, 1, 15, 9),
  );
  final recurringExpense = ExpenseItem(
    id: 'expense2',
    name: 'Rent',
    monthlyPayment: 1200,
    icon: Icons.home,
    createdAt: DateTime(2026, 1, 5, 9),
  );
  final deletedRecurringExpense = ExpenseItem(
    id: 'expense3',
    name: 'Gym',
    monthlyPayment: 50,
    icon: Icons.fitness_center,
    createdAt: DateTime(2026, 1, 10, 9),
  );
  final recurringSaving = SavingItem(
    id: 'saving1',
    name: 'Emergency Fund',
    monthlyContribution: 300,
    icon: Icons.savings,
    createdAt: DateTime(2026, 1, 8, 9),
  );

  group('FinanceModel', () {
    group('Add, Delete, and Restore Logic', () {
      test('addExpense should add an item, save, and request review', () async {
        expect(financeModel.expenses, isEmpty);

        await financeModel.addExpense(sampleExpense);

        expect(financeModel.expenses.length, 1);
        expect(financeModel.expenses.first.name, 'Groceries');

        verify(mockStorageService.saveData(
          incomes: anyNamed('incomes'),
          expenses: [sampleExpense],
          savings: anyNamed('savings'),
          recentlyDeleted: anyNamed('recentlyDeleted'),
        )).called(1);

        verify(mockAppReviewService.incrementAndRequestReview()).called(1);
      });

      test('deleteExpense should move an item and request review', () async {
        await financeModel.addExpense(sampleExpense);
        clearInteractions(mockStorageService);
        clearInteractions(mockAppReviewService);

        await financeModel.deleteExpense(sampleExpense);

        expect(financeModel.expenses, isEmpty);
        expect(financeModel.deletedItems.length, 1);
        verify(mockStorageService.saveData(
            incomes: anyNamed('incomes'),
            expenses: [],
            savings: anyNamed('savings'),
            recentlyDeleted: anyNamed('recentlyDeleted')))
            .called(1);
        verify(mockAppReviewService.incrementAndRequestReview()).called(1);
      });

      test('restoreItem should move an item from deletedItems back to expenses and save', () async {
        await financeModel.addExpense(sampleExpense);
        await financeModel.deleteExpense(sampleExpense);

        expect(financeModel.deletedItems.length, 1);
        expect(financeModel.expenses, isEmpty);

        clearInteractions(mockStorageService);
        clearInteractions(mockAppReviewService);

        final deletedItem = financeModel.deletedItems.first;

        await financeModel.restoreItem(deletedItem);

        expect(financeModel.deletedItems, isEmpty);
        expect(financeModel.expenses.length, 1);
        expect(financeModel.expenses.first.name, 'Groceries');

        verify(mockStorageService.saveData(
          incomes: anyNamed('incomes'),
          expenses: anyNamed('expenses'),
          savings: anyNamed('savings'),
          recentlyDeleted: anyNamed('recentlyDeleted'),
        )).called(1);
        verify(mockAppReviewService.incrementAndRequestReview()).called(1);
      });
    });

    group('Data Loading', () {
      test('loadAllData should populate lists from storage service', () async {
        final dataFromStorage = {
          'incomes': <TransactionItem>[],
          'expenses': [sampleExpense.toJson()],
          'savings': <SavingItem>[],
          'recentlyDeleted': <DeletedItem>[],
        };

        when(mockStorageService.loadData()).thenAnswer((_) async => dataFromStorage);

        await financeModel.loadAllData();

        expect(financeModel.incomes, isEmpty);
        expect(financeModel.savings, isEmpty);
        expect(financeModel.expenses.length, 1);
        expect(financeModel.expenses.first.name, 'Groceries');
      });
    });

    group('Monthly history', () {
      test(
          'monthlyHistoryFor carries recurring items into following months and stops deleted items after deletion',
          () async {
        await financeModel.replaceAllData(
          incomes: [recurringIncome],
          expenses: [recurringExpense],
          savings: [recurringSaving],
          deletedItems: [
            DeletedItem(
              item: deletedRecurringExpense,
              category: Category.expense,
              deletedAt: DateTime(2026, 3, 20, 9),
            ),
          ],
        );

        final februaryHistory = financeModel.monthlyHistoryFor(
          DateTime(2026, 2, 1),
        );
        final aprilHistory = financeModel.monthlyHistoryFor(
          DateTime(2026, 4, 1),
        );

        expect(
          februaryHistory.entries.map((entry) => entry.name),
          containsAll(<String>['Salary', 'Rent', 'Gym', 'Emergency Fund']),
        );
        expect(februaryHistory.totalIncome, 5000);
        expect(februaryHistory.totalExpenses, 1250);
        expect(februaryHistory.totalSavings, 300);
        expect(februaryHistory.disposableIncome, 3450);

        expect(
          aprilHistory.entries.map((entry) => entry.name),
          containsAll(<String>['Salary', 'Rent', 'Emergency Fund']),
        );
        expect(
          aprilHistory.entries.map((entry) => entry.name),
          isNot(contains('Gym')),
        );
        expect(aprilHistory.totalExpenses, 1200);
      });

      test('availableHistoryMonths spans from the earliest tracked month to now',
          () async {
        await financeModel.replaceAllData(
          incomes: [
            TransactionItem(
              id: 'income-old',
              name: 'Consulting',
              amount: 2000,
              icon: Icons.work,
              createdAt: DateTime(2025, 11, 1, 9),
              frequency: IncomeFrequency.none,
              incomeDate: DateTime(2025, 11, 4, 9),
            ),
          ],
          expenses: const [],
          savings: const [],
          deletedItems: const [],
        );

        final availableMonths = financeModel.availableHistoryMonths;
        final currentMonth = DateTime(DateTime.now().year, DateTime.now().month);

        expect(availableMonths.first, DateTime(2025, 11));
        expect(availableMonths.last, currentMonth);
      });

      test('sealed previous months stay stable after a recurring item is edited',
          () async {
        final now = DateTime.now();
        final previousMonth = DateTime(now.year, now.month - 1, 1, 9);
        final previousOccurrence =
            DateTime(previousMonth.year, previousMonth.month, 15, 9);
        final recurringItem = TransactionItem(
          id: 'stable-income',
          name: 'Salary',
          amount: 5000,
          icon: Icons.attach_money,
          createdAt: previousMonth,
          frequency: IncomeFrequency.monthly,
          incomeDate: previousOccurrence,
        );

        await financeModel.replaceAllData(
          incomes: [recurringItem],
          expenses: const [],
          savings: const [],
          deletedItems: const [],
        );

        final updatedItem = TransactionItem(
          id: recurringItem.id,
          name: recurringItem.name,
          amount: 6500,
          icon: recurringItem.icon,
          createdAt: recurringItem.createdAt,
          frequency: recurringItem.frequency,
          incomeDate: recurringItem.incomeDate,
        );

        await financeModel.updateItem(recurringItem, updatedItem);

        final previousHistory = financeModel.monthlyHistoryFor(previousMonth);
        final currentHistory = financeModel.monthlyHistoryFor(
          DateTime(now.year, now.month, 1),
        );

        expect(previousHistory.totalIncome, 5000);
        expect(currentHistory.totalIncome, 6500);
        expect(
          financeModel.monthlyHistorySnapshots.map((snapshot) => snapshot.month),
          contains(DateTime(previousMonth.year, previousMonth.month)),
        );
      });

      test('closeActiveMonth seals the active month and advances to the next one',
          () async {
        final now = DateTime.now();
        final activeMonth = DateTime(now.year, now.month, 1, 9);
        final nextMonth = DateTime(now.year, now.month + 1, 1);
        final recurringItem = TransactionItem(
          id: 'active-income',
          name: 'Salary',
          amount: 5000,
          icon: Icons.attach_money,
          createdAt: activeMonth,
          frequency: IncomeFrequency.monthly,
          incomeDate: DateTime(activeMonth.year, activeMonth.month, 15, 9),
        );

        await financeModel.replaceAllData(
          incomes: [recurringItem],
          expenses: const [],
          savings: const [],
          deletedItems: const [],
          activeFinanceMonth: DateTime(activeMonth.year, activeMonth.month),
        );
        clearInteractions(mockStorageService);
        clearInteractions(mockAppReviewService);

        final closedSnapshot = await financeModel.closeActiveMonth();

        expect(closedSnapshot.month, DateTime(activeMonth.year, activeMonth.month));
        expect(closedSnapshot.totalIncome, 5000);
        expect(financeModel.activeFinanceMonth, nextMonth);
        expect(financeModel.availableHistoryMonths.last, nextMonth);
        expect(
          financeModel.monthlyHistorySnapshots.map((snapshot) => snapshot.month),
          contains(DateTime(activeMonth.year, activeMonth.month)),
        );
        expect(
          financeModel.monthlyHistoryFor(nextMonth).totalIncome,
          5000,
        );
        verify(mockStorageService.saveActiveFinanceMonth(nextMonth)).called(1);
        verifyNever(mockAppReviewService.incrementAndRequestReview());
      });
    });
  });
}
