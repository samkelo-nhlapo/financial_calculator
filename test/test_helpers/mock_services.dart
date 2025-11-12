import 'package:financial_calculator/core/services/app_review_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/services/finance_service.dart';
import 'package:flutter/material.dart';
import 'package:mocktail/mocktail.dart';

// --- Mocks using Mocktail ---
// Mocktail is a popular package that makes creating mock classes simple.
// It automatically handles implementing the class, so we just declare it.

/// A mock implementation of [FinanceService] for testing.
/// Use this to control the outputs of financial calculations in tests.
class MockFinanceService extends Mock implements FinanceService {}

/// A mock implementation of [LocalStorageService] for testing.
/// Use this to simulate loading from and saving to storage without
/// touching the actual device disk.
class MockLocalStorageService extends Mock implements LocalStorageService {}

/// A mock implementation of [ThemeService] for testing.
/// Use this to control the theme state in widget tests.
class MockThemeService extends Mock implements ThemeService {}

// MOCK CLASS FOR THE REVIEW SERVICE
class MockAppReviewService extends Mock implements AppReviewService {}


// --- Helper Functions for Easy Mock Setup ---

/// A helper function to create a fully initialized [MockLocalStorageService].
/// You can provide mock data that the service will return when `loadData()` is called.
MockLocalStorageService getMockLocalStorageService({
  List<TransactionItem>? incomes,
  List<ExpenseItem>? expenses,
  List<SavingItem>? savings,
}) {
  // Create the mock instance
  final mockService = MockLocalStorageService();

  // Define the default behavior for `loadData`.
  // It will return a map with the provided lists, or empty lists if null.
  when(() => mockService.loadData()).thenAnswer(
        (_) async => {
      'incomes': incomes ?? [],
      'expenses': expenses ?? [],
      'savings': savings ?? [],
      'recentlyDeleted': [],
    },
  );

  // Define the default behavior for `saveData`.
  // We use `any()` from mocktail to match any arguments.
  // The function will successfully complete without doing anything.
  when(
        () => mockService.saveData(
      incomes: any(named: 'incomes'),
      expenses: any(named: 'expenses'),
      savings: any(named: 'savings'),
      recentlyDeleted: any(named: 'recentlyDeleted'),
    ),
  ).thenAnswer((_) async {});

  return mockService;

}

/// A helper function to create a fully initialized [MockThemeService].
MockThemeService getMockThemeService() {
  final mockService = MockThemeService();


  // Define default behavior for the theme service properties and methods.
  when(() => mockService.themeMode).thenReturn(ThemeMode.dark);
  when(() => mockService.setTheme(any())).thenAnswer((_) async {});

  return mockService;
}

MockAppReviewService getMockAppReviewService(){
  final mockService = MockAppReviewService();

  when(() => mockService.incrementAndRequestReview()).thenAnswer((_) async {});

  return mockService;


}
