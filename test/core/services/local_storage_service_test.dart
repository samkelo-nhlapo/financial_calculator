import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/monthly_history.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late LocalStorageService localStorageService;
  late SharedPreferences sharedPreferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sharedPreferences = await SharedPreferences.getInstance();
    localStorageService = LocalStorageService(sharedPreferences);
  });

  group('LocalStorageService', () {
    group('saveData', () {
      test('should correctly encode and save all lists', () async {
        final incomesToSave = [
          TransactionItem(name: 'Salary', amount: 5000, icon: Icons.work)
        ];
        final expensesToSave = [
          ExpenseItem(name: 'Rent', monthlyPayment: 1500, icon: Icons.house)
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

        await localStorageService.saveData(
          incomes: incomesToSave,
          expenses: expensesToSave,
          savings: savingsToSave,
          recentlyDeleted: deletedToSave,
        );

        expect(sharedPreferences.getString('incomes'),
            contains('"name":"Salary"'));
        expect(
            sharedPreferences.getString('expenses'), contains('"name":"Rent"'));
        expect(
            sharedPreferences.getString('savings'), contains('"name":"401k"'));
        expect(sharedPreferences.getString('recentlyDeleted'),
            contains('"name":"Old Job"'));
      });
    });

    group('monthly history snapshots', () {
      test('should persist monthly history snapshots', () async {
        final snapshots = [
          MonthlyHistorySnapshot(
            month: DateTime(2026, 2, 1),
            entries: [
              MonthlyHistoryEntry(
                itemId: 'income-1',
                category: MonthlyHistoryCategory.income,
                name: 'Salary',
                icon: Icons.attach_money,
                amount: 5000,
                occursOn: DateTime(2026, 2, 15, 9),
                isRecurring: true,
              ),
            ],
          ),
        ];

        await localStorageService.saveMonthlyHistorySnapshots(snapshots);

        expect(
          sharedPreferences.getString('monthlyHistorySnapshots'),
          contains('"month":"2026-02-01T00:00:00.000"'),
        );
        expect(
          sharedPreferences.getString('monthlyHistorySnapshots'),
          contains('"name":"Salary"'),
        );
      });

      test('should decode stored monthly history snapshots', () async {
        await sharedPreferences.setString(
          'monthlyHistorySnapshots',
          '[{"month":"2026-02-01T00:00:00.000","entries":[{"itemId":"income-1","category":"income","name":"Salary","icon":${Icons.attach_money.codePoint},"amount":5000.0,"occursOn":"2026-02-15T09:00:00.000","isRecurring":true}]}]',
        );

        final snapshots = await localStorageService.loadMonthlyHistorySnapshots();

        expect(snapshots, hasLength(1));
        expect(snapshots.single.month, DateTime(2026, 2, 1));
        expect(snapshots.single.entries.single.name, 'Salary');
      });

      test('should gracefully handle malformed monthly history JSON', () async {
        await sharedPreferences.setString('monthlyHistorySnapshots', '{bad json');

        final snapshots = await localStorageService.loadMonthlyHistorySnapshots();

        expect(snapshots, isEmpty);
      });
    });

    group('active finance month', () {
      test('should persist the active finance month', () async {
        await localStorageService.saveActiveFinanceMonth(DateTime(2026, 4, 19));

        expect(
          sharedPreferences.getString('activeFinanceMonth'),
          '2026-04-01T00:00:00.000',
        );
      });

      test('should decode the stored active finance month', () async {
        await sharedPreferences.setString(
          'activeFinanceMonth',
          '2026-05-01T00:00:00.000',
        );

        final activeMonth = await localStorageService.loadActiveFinanceMonth();

        expect(activeMonth, DateTime(2026, 5, 1));
      });

      test('should return null for a malformed stored active finance month',
          () async {
        await sharedPreferences.setString('activeFinanceMonth', 'bad-date');

        final activeMonth = await localStorageService.loadActiveFinanceMonth();

        expect(activeMonth, isNull);
      });
    });

    group('loadData', () {
      test('should return empty lists when no data is saved', () async {
        final loadedData = await localStorageService.loadData();

        expect(loadedData['incomes'], isEmpty);
        expect(loadedData['expenses'], isEmpty);
        expect(loadedData['savings'], isEmpty);
        expect(loadedData['recentlyDeleted'], isEmpty);
      });

      test('should correctly decode populated lists when data is present',
          () async {
        await sharedPreferences.setString('incomes',
            '[{"id":"1","name":"Salary","amount":5000.0,"createdAt":"2023-01-01T12:00:00.000Z","icon":${Icons.work.codePoint}}]');
        await sharedPreferences.setString('expenses',
            '[{"id":"2","name":"Rent","monthlyPayment":1500.0,"totalAmount":0.0,"isPayoff":false,"paymentFrequency":"monthly","createdAt":"2023-01-01T12:00:00.000Z","icon":${Icons.house.codePoint}}]');
        await sharedPreferences.setString('savings',
            '[{"id":"3","name":"401k","monthlyContribution":500.0,"type":"general","totalAmount":0.0,"targetDate":null,"createdAt":"2023-01-01T12:00:00.000Z","icon":${Icons.savings.codePoint}}]');
        await sharedPreferences.setString('recentlyDeleted', '[]');

        final loadedData = await localStorageService.loadData();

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

      test('should skip malformed entries without dropping valid ones',
          () async {
        await sharedPreferences.setString('expenses',
            '[{"id":"2","name":"Rent","monthlyPayment":1500.0,"totalAmount":0.0,"isPayoff":false,"paymentFrequency":"monthly","createdAt":"2023-01-01T12:00:00.000Z","icon":${Icons.house.codePoint}},{"id":"bad"}]');

        final loadedData = await localStorageService.loadData();

        expect(loadedData['expenses'], isA<List<ExpenseItem>>());
        expect(loadedData['expenses']!.length, 1);
        expect(loadedData['expenses']!.first.name, 'Rent');
      });

      test('should gracefully handle malformed JSON', () async {
        await sharedPreferences.setString('incomes', 'this is not json');
        await sharedPreferences.setString('expenses', '[{invalid}]');

        final loadedData = await localStorageService.loadData();

        expect(loadedData['incomes'], isEmpty);
        expect(loadedData['expenses'], isEmpty);
        expect(loadedData['savings'], isEmpty);
        expect(loadedData['recentlyDeleted'], isEmpty);
      });
    });

    group('recurring reminder settings', () {
      test('should return the default reminder lead time when unset', () {
        expect(
          localStorageService.getRecurringIncomeReminderDays(),
          LocalStorageService.defaultRecurringIncomeReminderDays,
        );
      });

      test('should persist recurring reminder lead time updates', () async {
        await localStorageService.setRecurringIncomeReminderDays(5);

        expect(localStorageService.getRecurringIncomeReminderDays(), 5);
        expect(sharedPreferences.getInt('recurring_income_reminder_days'), 5);
      });
    });

    group('currency settings', () {
      test('should return null when no preferred currency is stored', () {
        expect(localStorageService.getCurrencyCode(), isNull);
      });

      test('should persist the preferred currency code in uppercase', () async {
        await localStorageService.setCurrencyCode('eur');

        expect(localStorageService.getCurrencyCode(), 'EUR');
        expect(sharedPreferences.getString('preferred_currency_code'), 'EUR');
      });

      test('should clear the preferred currency code when reset', () async {
        await localStorageService.setCurrencyCode('USD');
        await localStorageService.setCurrencyCode(null);

        expect(localStorageService.getCurrencyCode(), isNull);
        expect(sharedPreferences.getString('preferred_currency_code'), isNull);
      });
    });
  });
}
