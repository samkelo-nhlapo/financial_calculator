import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Use `late` because it will be initialized in setUp.
  late LocalStorageService localStorageService;
  late SharedPreferences sharedPreferences;

  // This setup runs before each test.
  // We make it async to handle the SharedPreferences initialization.
  setUp(() async {
    // --- THIS IS THE PRIMARY FIX ---
    // 1. Set mock values for SharedPreferences.
    SharedPreferences.setMockInitialValues({});
    // 2. Create the mock instance.
    sharedPreferences = await SharedPreferences.getInstance();
    // 3. Pass the mock instance to the service constructor.
    localStorageService = LocalStorageService(sharedPreferences);
  });

  group('LocalStorageService', () {
    group('saveData', () {
      test('should correctly encode and save all lists', () async {
        // Arrange
        final incomesToSave = [
          TransactionItem(name: 'Salary', amount: 5000, icon: Icons.work)
        ];
        final expensesToSave = [
          ExpenseItem(
              name: 'Rent', monthlyPayment: 1500, icon: Icons.house)
        ];
        final savingsToSave = [
          SavingItem(
              name: '401k',
              monthlyContribution: 500,
              type: SavingType.general,
              icon: Icons.savings)
        ];
        final deletedToSave = [
          DeletedItem(
            item: TransactionItem(
                name: 'Old Job', amount: 2000, icon: Icons.work_off),
            category: Category.income,
            deletedAt: DateTime(2023, 5, 10),
          ),
        ];

        // Act
        await localStorageService.saveData(
          incomes: incomesToSave,
          expenses: expensesToSave,
          savings: savingsToSave,
          recentlyDeleted: deletedToSave,
        );

        // Assert: Use the instance we already have, no need to call getInstance() again.
        expect(sharedPreferences.getString('incomes'), contains('"name":"Salary"'));
        expect(sharedPreferences.getString('expenses'), contains('"name":"Rent"'));
        expect(sharedPreferences.getString('savings'), contains('"name":"401k"'));
        expect(sharedPreferences.getString('recentlyDeleted'), contains('"name":"Old Job"'));
      });
    });

    group('loadData', () {
      test('should return empty lists when no data is saved', () async {
        // Arrange: setUp() already creates an empty mock.

        // Act
        final loadedData = await localStorageService.loadData();

        // Assert
        expect(loadedData['incomes'], isEmpty);
        expect(loadedData['expenses'], isEmpty);
        expect(loadedData['savings'], isEmpty);
        expect(loadedData['recentlyDeleted'], isEmpty);
      });

      test('should correctly decode populated lists when data is present', () async {
        // Arrange: Manually set values in our mock instance.
        // Note: I've corrected the JSON to match your latest models.
        await sharedPreferences.setString('incomes', '[{"id":"1","name":"Salary","amount":5000.0,"createdAt":"2023-01-01T12:00:00.000Z","icon":${Icons.work.codePoint}}]');
        await sharedPreferences.setString('expenses', '[{"id":"2","name":"Rent","monthlyPayment":1500.0,"totalAmount":0.0,"isPayoff":false,"paymentFrequency":"monthly","createdAt":"2023-01-01T12:00:00.000Z","icon":${Icons.house.codePoint}}]');
        await sharedPreferences.setString('savings', '[{"id":"3","name":"401k","monthlyContribution":500.0,"type":"general","totalAmount":0.0,"targetDate":null,"createdAt":"2023-01-01T12:00:00.000Z","icon":${Icons.savings.codePoint}}]');
        await sharedPreferences.setString('recentlyDeleted', '[]');

        // Act
        final loadedData = await localStorageService.loadData();

        // Assert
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

      test('should gracefully handle malformed JSON', () async {
        // Arrange
        await sharedPreferences.setString('incomes', 'this is not json');
        await sharedPreferences.setString('expenses', '[{invalid}]');

        // Act
        final loadedData = await localStorageService.loadData();

        // Assert
        expect(loadedData['incomes'], isEmpty);
        expect(loadedData['expenses'], isEmpty);
        expect(loadedData['savings'], isEmpty);
        expect(loadedData['recentlyDeleted'], isEmpty);
      });
    });
  });
}
