import 'package:financial_calculator/core/services/app_review_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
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
  });

  final sampleExpense = ExpenseItem(
    id: 'expense1',
    name: 'Groceries',
    monthlyPayment: 300,
    icon: Icons.shopping_cart,
    createdAt: DateTime(2024, 1, 1),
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
  });
}
