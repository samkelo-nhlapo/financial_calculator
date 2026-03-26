import 'package:financial_calculator/core/services/app_review_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/monthly_history.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/services/finance_service.dart';
import 'package:flutter/material.dart';
import 'package:mocktail/mocktail.dart';

class MockFinanceService extends Mock implements FinanceService {}

class MockLocalStorageService extends Mock implements LocalStorageService {}

class MockThemeService extends Mock implements ThemeService {}

class MockAppReviewService extends Mock implements AppReviewService {}

MockLocalStorageService getMockLocalStorageService({
  List<TransactionItem>? incomes,
  List<ExpenseItem>? expenses,
  List<SavingItem>? savings,
}) {
  final mockService = MockLocalStorageService();

  when(() => mockService.loadData()).thenAnswer(
        (_) async => {
      'incomes': incomes ?? [],
      'expenses': expenses ?? [],
      'savings': savings ?? [],
      'recentlyDeleted': [],
    },
  );

  when(
        () => mockService.saveData(
      incomes: any(named: 'incomes'),
      expenses: any(named: 'expenses'),
      savings: any(named: 'savings'),
      recentlyDeleted: any(named: 'recentlyDeleted'),
    ),
  ).thenAnswer((_) async {});

  when(() => mockService.loadMonthlyHistorySnapshots()).thenAnswer(
        (_) async => <MonthlyHistorySnapshot>[],
      );
  when(
        () => mockService.saveMonthlyHistorySnapshots(any()),
      ).thenAnswer((_) async {});
  when(() => mockService.loadActiveFinanceMonth()).thenAnswer((_) async => null);
  when(() => mockService.saveActiveFinanceMonth(any())).thenAnswer((_) async {});

  return mockService;
}

MockThemeService getMockThemeService() {
  final mockService = MockThemeService();

  when(() => mockService.themeMode).thenReturn(ThemeMode.dark);
  when(() => mockService.setTheme(any())).thenAnswer((_) async {});

  return mockService;
}

MockAppReviewService getMockAppReviewService(){
  final mockService = MockAppReviewService();

  when(() => mockService.incrementAndRequestReview()).thenAnswer((_) async {});

  return mockService;
}
