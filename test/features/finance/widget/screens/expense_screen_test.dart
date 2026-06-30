import 'package:financial_calculator/core/services/notification_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/screens/expense_screen.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../../../../test_helpers/mock_services.dart';

class MockNotificationService extends Mock implements NotificationService {}

Widget createTestableWidget({
  required Widget child,
  required FinanceModel financeModel,
  required ThemeService themeService,
  required LocalStorageService localStorageService,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: themeService),
      ChangeNotifierProvider.value(value: localStorageService),
      ChangeNotifierProvider.value(value: financeModel),
    ],
    child: MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ThemeService themeService;
  late LocalStorageService localStorageService;
  late MockNotificationService notificationService;

  setUpAll(() {
    tzdata.initializeTimeZones();
    registerFallbackValue(IncomeFrequency.none);
    registerFallbackValue(tz.TZDateTime.now(tz.local));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();
    themeService = ThemeService(sharedPreferences);
    localStorageService = LocalStorageService(sharedPreferences);
    notificationService = MockNotificationService();

    when(
      () => notificationService.scheduleIncomeReminder(
        any(),
        any(),
        frequency: any(named: 'frequency'),
        reminderDays: any(named: 'reminderDays'),
        notificationTitle: any(named: 'notificationTitle'),
        notificationBody: any(named: 'notificationBody'),
      ),
    ).thenAnswer((_) async => true);
    when(() => notificationService.cancelNotification(any())).thenAnswer(
      (_) async {},
    );
  });

  Future<FinanceModel> pumpExpenseScreen(
    WidgetTester tester, {
    List<TransactionItem>? incomes,
  }) async {
    final financeModel = FinanceModel(
      storageService: getMockLocalStorageService(incomes: incomes ?? []),
      reviewService: getMockAppReviewService(),
    );
    await financeModel.loadAllData();

    await tester.pumpWidget(
      createTestableWidget(
        child: ExpenseScreen(notificationService: notificationService),
        financeModel: financeModel,
        themeService: themeService,
        localStorageService: localStorageService,
      ),
    );
    await tester.pumpAndSettle();

    return financeModel;
  }

  Future<void> addRecurringIncome(
    WidgetTester tester, {
    String name = 'Salary',
    String amount = '5000',
  }) async {
    await tester.tap(find.byTooltip('Add Income'));
    await tester.pumpAndSettle();

    await tester.enterText(find.bySemanticsLabel('Name'), name);
    await tester.enterText(find.bySemanticsLabel('Amount'), amount);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select a date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAVE'));
    await tester.pumpAndSettle();
  }

  group('ExpenseScreen Widget Tests', () {
    testWidgets('opens monthly history when swiping left on the main screen',
        (WidgetTester tester) async {
      await pumpExpenseScreen(tester);

      await tester.fling(
        find.byKey(const ValueKey<String>('mainFinanceSwipeArea')),
        const Offset(-520, 0),
        1200,
      );
      await tester.pumpAndSettle();

      expect(find.text('Monthly History'), findsWidgets);
    });

    testWidgets('opens calculator from bottom navigation and calculates',
        (WidgetTester tester) async {
      await pumpExpenseScreen(tester);

      await tester.tap(find.byIcon(Icons.calculate_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Calculator'), findsWidgets);

      await tester.tap(find.text('7'));
      await tester.tap(find.text('+'));
      await tester.tap(find.text('8'));
      await tester.tap(find.text('='));
      await tester.pumpAndSettle();

      final value = tester.widget<Text>(
        find.byKey(const ValueKey<String>('calculatorCurrentValue')),
      );
      expect(value.data, '15');
    });

    testWidgets('should display a list of expenses from the model',
        (WidgetTester tester) async {
      final mockExpense = ExpenseItem(
        name: 'Mock Rent',
        monthlyPayment: 1200,
        icon: Icons.home,
      );
      final financeModel = FinanceModel(
        storageService: getMockLocalStorageService(expenses: [mockExpense]),
        reviewService: getMockAppReviewService(),
      );
      await financeModel.loadAllData();

      await tester.pumpWidget(createTestableWidget(
        child: ExpenseScreen(notificationService: notificationService),
        financeModel: financeModel,
        themeService: themeService,
        localStorageService: localStorageService,
      ));

      await tester.pumpAndSettle();
      await tester.tap(find.text('Expenses'));
      await tester.pumpAndSettle();

      expect(find.text('Mock Rent'), findsOneWidget);
      final rentTile = find.ancestor(
        of: find.text('Mock Rent'),
        matching: find.byType(ListTile),
      );
      expect(
        find.descendant(
          of: rentTile,
          matching: find.textContaining('1,200.00'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('should schedule a reminder when adding recurring income',
        (WidgetTester tester) async {
      final financeModel = FinanceModel(
        storageService: getMockLocalStorageService(),
        reviewService: getMockAppReviewService(),
      );
      await financeModel.loadAllData();

      await tester.pumpWidget(
        createTestableWidget(
          child: ExpenseScreen(notificationService: notificationService),
          financeModel: financeModel,
          themeService: themeService,
          localStorageService: localStorageService,
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add Income'));
      await tester.pumpAndSettle();

      await tester.enterText(find.bySemanticsLabel('Name'), 'Salary');
      await tester.enterText(find.bySemanticsLabel('Amount'), '5000');
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select a date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SAVE'));
      await tester.pumpAndSettle();

      final income = financeModel.incomes.single;
      verify(
        () => notificationService.scheduleIncomeReminder(
          NotificationService.notificationIdFor(income.id),
          any(),
          frequency: IncomeFrequency.monthly,
          reminderDays: 3,
          notificationTitle: any(named: 'notificationTitle'),
          notificationBody: any(named: 'notificationBody'),
        ),
      ).called(1);
    });

    testWidgets(
        'should show a dialog when a recurring reminder cannot be scheduled',
        (WidgetTester tester) async {
      when(
        () => notificationService.scheduleIncomeReminder(
          any(),
          any(),
          frequency: any(named: 'frequency'),
          reminderDays: any(named: 'reminderDays'),
          notificationTitle: any(named: 'notificationTitle'),
          notificationBody: any(named: 'notificationBody'),
        ),
      ).thenAnswer((_) async => false);

      final financeModel = await pumpExpenseScreen(tester);

      await addRecurringIncome(tester);

      expect(find.text('Reminder not scheduled'), findsOneWidget);
      expect(
        find.textContaining('Could not schedule a reminder'),
        findsOneWidget,
      );
      expect(financeModel.incomes.single.name, 'Salary');

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    });

    testWidgets(
        'should show a dialog when recurring reminder scheduling throws',
        (WidgetTester tester) async {
      when(
        () => notificationService.scheduleIncomeReminder(
          any(),
          any(),
          frequency: any(named: 'frequency'),
          reminderDays: any(named: 'reminderDays'),
          notificationTitle: any(named: 'notificationTitle'),
          notificationBody: any(named: 'notificationBody'),
        ),
      ).thenThrow(Exception('schedule failed'));

      final financeModel = await pumpExpenseScreen(tester);

      await addRecurringIncome(tester);

      expect(find.text('Reminder failed'), findsOneWidget);
      expect(find.textContaining('schedule failed'), findsOneWidget);
      expect(financeModel.incomes.single.name, 'Salary');

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    });

    testWidgets('should reschedule a reminder when editing recurring income',
        (WidgetTester tester) async {
      final recurringIncome = TransactionItem(
        name: 'Salary',
        amount: 5000,
        icon: Icons.attach_money,
        frequency: IncomeFrequency.monthly,
        incomeDate: DateTime(2026, 4, 25),
      );
      final financeModel = FinanceModel(
        storageService: getMockLocalStorageService(incomes: [recurringIncome]),
        reviewService: getMockAppReviewService(),
      );
      await financeModel.loadAllData();

      await tester.pumpWidget(
        createTestableWidget(
          child: ExpenseScreen(notificationService: notificationService),
          financeModel: financeModel,
          themeService: themeService,
          localStorageService: localStorageService,
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('Income'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salary'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SAVE'));
      await tester.pumpAndSettle();

      verify(
        () => notificationService.scheduleIncomeReminder(
          NotificationService.notificationIdFor(recurringIncome.id),
          any(),
          frequency: IncomeFrequency.monthly,
          reminderDays: 3,
          notificationTitle: any(named: 'notificationTitle'),
          notificationBody: any(named: 'notificationBody'),
        ),
      ).called(1);
    });

    testWidgets(
        'should cancel a reminder when editing recurring income to non-recurring',
        (WidgetTester tester) async {
      final recurringIncome = TransactionItem(
        name: 'Salary',
        amount: 5000,
        icon: Icons.attach_money,
        frequency: IncomeFrequency.monthly,
        incomeDate: DateTime(2026, 4, 25),
      );

      final financeModel = await pumpExpenseScreen(
        tester,
        incomes: [recurringIncome],
      );

      await tester.tap(find.text('Income'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salary'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SAVE'));
      await tester.pumpAndSettle();

      verify(
        () => notificationService.cancelNotification(
          NotificationService.notificationIdFor(recurringIncome.id),
        ),
      ).called(1);
      verifyNever(
        () => notificationService.scheduleIncomeReminder(
          any(),
          any(),
          frequency: any(named: 'frequency'),
          reminderDays: any(named: 'reminderDays'),
          notificationTitle: any(named: 'notificationTitle'),
          notificationBody: any(named: 'notificationBody'),
        ),
      );
      expect(financeModel.incomes.single.frequency, IncomeFrequency.none);
      expect(financeModel.incomes.single.incomeDate, isNull);
    });

    testWidgets('should cancel a reminder when deleting recurring income',
        (WidgetTester tester) async {
      final recurringIncome = TransactionItem(
        name: 'Salary',
        amount: 5000,
        icon: Icons.attach_money,
        frequency: IncomeFrequency.monthly,
        incomeDate: DateTime(2026, 4, 25),
      );
      final financeModel = FinanceModel(
        storageService: getMockLocalStorageService(incomes: [recurringIncome]),
        reviewService: getMockAppReviewService(),
      );
      await financeModel.loadAllData();

      await tester.pumpWidget(
        createTestableWidget(
          child: ExpenseScreen(notificationService: notificationService),
          financeModel: financeModel,
          themeService: themeService,
          localStorageService: localStorageService,
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('Income'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pumpAndSettle();

      verify(
        () => notificationService.cancelNotification(
          NotificationService.notificationIdFor(recurringIncome.id),
        ),
      ).called(1);
      expect(find.text('Salary'), findsNothing);
    });

    testWidgets(
        'should show a dialog when reminder cancellation fails during delete',
        (WidgetTester tester) async {
      final recurringIncome = TransactionItem(
        name: 'Salary',
        amount: 5000,
        icon: Icons.attach_money,
        frequency: IncomeFrequency.monthly,
        incomeDate: DateTime(2026, 4, 25),
      );

      when(() => notificationService.cancelNotification(any())).thenThrow(
        Exception('cancel failed'),
      );

      final financeModel = await pumpExpenseScreen(
        tester,
        incomes: [recurringIncome],
      );

      await tester.tap(find.text('Income'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pumpAndSettle();

      expect(find.text('Reminder failed'), findsOneWidget);
      expect(find.textContaining('cancel failed'), findsOneWidget);
      expect(financeModel.incomes, isEmpty);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Salary'), findsNothing);
    });
  });
}
