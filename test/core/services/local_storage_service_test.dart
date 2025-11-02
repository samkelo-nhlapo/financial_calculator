import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import the service and all the models it depends on
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/category.dart';

void main() {
  late LocalStorageService localStorageService;

  // This setup runs before each test to ensure we start with a clean state
  setUp(() {
    localStorageService = LocalStorageService();
  });

  group('LocalStorageService', () {
    // --- Test Group for saveData ---
    group('saveData', () {
      test('should correctly encode and save all lists to SharedPreferences', () async {
        // Arrange: Prepare mock data and a mock for SharedPreferences
        final mockData = <String, Object>{};
        SharedPreferences.setMockInitialValues(mockData);

        final incomesToSave = [TransactionItem(name: 'Salary', amount: 5000, icon: Icons.work)];
        final expensesToSave = [ExpenseItem(name: 'Rent', monthlyPayment: 1500, isPayoff: false, icon: Icons.house)];
        final savingsToSave = [SavingItem(name: '401k', monthlyContribution: 500, type: SavingType.goalBased, icon: Icons.savings)];

        final deletedToSave = [
          // THIS IS THE FIX: Added the required 'createdAt' parameter
          DeletedItem(
            item: TransactionItem(name: 'Old Job', amount: 2000, icon: Icons.work_off),
            category: Category.income,
            createdAt: DateTime(2023, 5, 1), // Added dummy creation date
            deletedAt: DateTime(2023, 5, 10),
          ),
        ];

        // Act: Call the method we are testing
        await localStorageService.saveData(
          incomes: incomesToSave,
          expenses: expensesToSave,
          savings: savingsToSave,
          recentlyDeleted: deletedToSave,
        );

        // Assert: Check if the mock SharedPreferences instance contains the correctly encoded JSON strings
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('incomes'), isNotNull);
        expect(prefs.getString('incomes'), contains('"name":"Salary"'));

        expect(prefs.getString('expenses'), isNotNull);
        expect(prefs.getString('expenses'), contains('"name":"Rent"'));

        expect(prefs.getString('savings'), isNotNull);
        expect(prefs.getString('savings'), contains('"name":"401k"'));

        expect(prefs.getString('recentlyDeleted'), isNotNull);
        expect(prefs.getString('recentlyDeleted'), contains('"name":"Old Job"'));
      });
    });

    // --- Test Group for loadData ---
    group('loadData', () {
      test('should return empty lists when no data is saved', () async {
        // Arrange: Set up a completely empty mock for SharedPreferences
        SharedPreferences.setMockInitialValues({});

        // Act: Call the load method
        final loadedData = await localStorageService.loadData();

        // Assert: Verify that all lists are empty and not null
        expect(loadedData['incomes'], isEmpty);
        expect(loadedData['expenses'], isEmpty);
        expect(loadedData['savings'], isEmpty);
        expect(loadedData['recentlyDeleted'], isEmpty);
      });

      test('should correctly decode and return populated lists when data is present', () async {
        // Arrange: Pre-populate the mock SharedPreferences with valid JSON data
        SharedPreferences.setMockInitialValues({
          'incomes': '[{"name":"Salary","amount":5000.0,"createdAt":"2023-01-01T12:00:00.000","icon":${Icons.work.codePoint}}]',
          'expenses': '[{"name":"Rent","totalAmount":0.0,"monthlyPayment":1500.0,"isPayoff":false,"createdAt":"2023-01-01T12:00:00.000","icon":${Icons.house.codePoint}}]',
          'savings': '[{"name":"401k","monthlyContribution":500.0,"type":"fixed","createdAt":"2023-01-01T12:00:00.000","icon":${Icons.savings.codePoint}}]',
          'recentlyDeleted': '[]', // An empty list is valid data
        });

        // Act: Call the load method
        final loadedData = await localStorageService.loadData();

        // Assert: Verify that the data was correctly deserialized into model objects
        expect(loadedData['incomes'], isA<List<TransactionItem>>());
        expect(loadedData['incomes']!.length, 1);
        expect(loadedData['incomes']!.first.name, 'Salary');

        expect(loadedData['expenses'], isA<List<ExpenseItem>>());
        expect(loadedData['expenses']!.length, 1);
        expect(loadedData['expenses']!.first.name, 'Rent');

        expect(loadedData['savings'], isA<List<SavingItem>>());
        expect(loadedData['savings']!.length, 1);
        expect(loadedData['savings']!.first.name, '401k');

        expect(loadedData['recentlyDeleted'], isEmpty);
      });

      test('should gracefully handle malformed or invalid JSON', () async {
        // Arrange: Pre-populate with junk data that is not valid JSON
        SharedPreferences.setMockInitialValues({
          'incomes': 'this is not json',
          'expenses': '[{invalid}]',
        });

        // Act: Call the load method
        final loadedData = await localStorageService.loadData();

        // Assert: The service should catch the error and return empty lists instead of crashing
        expect(loadedData['incomes'], isEmpty);
        expect(loadedData['expenses'], isEmpty);
        expect(loadedData['savings'], isEmpty); // Should be empty as it wasn't in prefs
        expect(loadedData['recentlyDeleted'], isEmpty);
      });
    });
  });
}
