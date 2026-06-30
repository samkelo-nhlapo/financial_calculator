import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/screens/history_screen.dart';
import 'package:financial_calculator/features/finance/screens/monthly_history_screen.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../test_helpers/mock_services.dart';

Widget createTestableWidget({
  required Widget child,
  required FinanceModel financeModel,
  required LocalStorageService localStorageService,
}) {
  return MultiProvider(
    providers: [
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

  late LocalStorageService localStorageService;
  late FinanceModel financeModel;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();
    localStorageService = LocalStorageService(sharedPreferences);
    financeModel = FinanceModel(
      storageService: localStorageService,
      reviewService: getMockAppReviewService(),
    );
  });

  testWidgets('monthly history screen shows monthly activity', (tester) async {
    final now = DateTime.now();

    await financeModel.replaceAllData(
      incomes: [
        TransactionItem(
          name: 'Salary',
          amount: 5000,
          icon: Icons.attach_money,
          createdAt: DateTime(now.year, now.month, 1, 9),
          frequency: IncomeFrequency.monthly,
          incomeDate: DateTime(now.year, now.month, 10, 9),
        ),
      ],
      expenses: [
        ExpenseItem(
          name: 'Rent',
          monthlyPayment: 1200,
          icon: Icons.home,
          createdAt: DateTime(now.year, now.month, 5, 9),
        ),
      ],
      savings: [
        SavingItem(
          name: 'Emergency Fund',
          monthlyContribution: 300,
          icon: Icons.savings,
          createdAt: DateTime(now.year, now.month, 8, 9),
        ),
      ],
      deletedItems: [
        DeletedItem(
          item: ExpenseItem(
            name: 'Old Gym',
            monthlyPayment: 50,
            icon: Icons.fitness_center,
            createdAt: DateTime(now.year, now.month - 1, 3, 9),
          ),
          category: Category.expense,
          deletedAt: DateTime(now.year, now.month, 12, 9),
        ),
      ],
    );

    await tester.pumpWidget(
      createTestableWidget(
        child: const MonthlyHistoryScreen(),
        financeModel: financeModel,
        localStorageService: localStorageService,
      ),
    );
    await tester.pumpAndSettle();

    final monthlyScrollable = find.byType(Scrollable).first;

    expect(find.text('Monthly History'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Salary'),
      300,
      scrollable: monthlyScrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Salary'), findsOneWidget);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('Emergency Fund'), findsOneWidget);
  });

  testWidgets('history screen shows deleted items', (tester) async {
    final now = DateTime.now();

    await financeModel.replaceAllData(
      incomes: const [],
      expenses: const [],
      savings: const [],
      deletedItems: [
        DeletedItem(
          item: ExpenseItem(
            name: 'Old Gym',
            monthlyPayment: 50,
            icon: Icons.fitness_center,
            createdAt: DateTime(now.year, now.month - 1, 3, 9),
          ),
          category: Category.expense,
          deletedAt: DateTime(now.year, now.month, 12, 9),
        ),
      ],
    );

    await tester.pumpWidget(
      createTestableWidget(
        child: const HistoryScreen(),
        financeModel: financeModel,
        localStorageService: localStorageService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Deleted Items'), findsOneWidget);
    expect(find.text('Old Gym'), findsOneWidget);
  });

  testWidgets('allows browsing to a previous month', (tester) async {
    final now = DateTime.now();
    final previousMonth = DateTime(now.year, now.month - 1, 1);

    await financeModel.replaceAllData(
      incomes: [
        TransactionItem(
          name: 'Bonus',
          amount: 800,
          icon: Icons.card_giftcard,
          createdAt: DateTime(previousMonth.year, previousMonth.month, 1, 9),
          frequency: IncomeFrequency.none,
          incomeDate: DateTime(previousMonth.year, previousMonth.month, 12, 9),
        ),
      ],
      expenses: const [],
      savings: const [],
      deletedItems: const [],
    );

    await tester.pumpWidget(
      createTestableWidget(
        child: const MonthlyHistoryScreen(),
        financeModel: financeModel,
        localStorageService: localStorageService,
      ),
    );
    await tester.pumpAndSettle();

    final monthlyScrollable = find.byType(Scrollable).first;

    expect(find.text('Bonus'), findsNothing);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Bonus'),
      300,
      scrollable: monthlyScrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Bonus'), findsOneWidget);
  });

  testWidgets('allows jumping directly to an older month from the picker',
      (tester) async {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 1);
    final twoMonthsAgo = DateTime(now.year, now.month - 2, 1);

    await financeModel.replaceAllData(
      incomes: [
        TransactionItem(
          name: 'Salary',
          amount: 5000,
          icon: Icons.attach_money,
          createdAt: DateTime(currentMonth.year, currentMonth.month, 1, 9),
          frequency: IncomeFrequency.monthly,
          incomeDate: DateTime(currentMonth.year, currentMonth.month, 10, 9),
        ),
        TransactionItem(
          name: 'Freelance',
          amount: 1200,
          icon: Icons.work,
          createdAt: DateTime(twoMonthsAgo.year, twoMonthsAgo.month, 1, 9),
          frequency: IncomeFrequency.none,
          incomeDate: DateTime(twoMonthsAgo.year, twoMonthsAgo.month, 18, 9),
        ),
      ],
      expenses: const [],
      savings: const [],
      deletedItems: const [],
    );

    await tester.pumpWidget(
      createTestableWidget(
        child: const MonthlyHistoryScreen(),
        financeModel: financeModel,
        localStorageService: localStorageService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Freelance'), findsNothing);
    expect(find.byKey(const ValueKey<String>('historyMonthPickerButton')),
        findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('historyMonthPickerButton')),
    );
    await tester.pumpAndSettle();

    final monthOption = find.byKey(
      ValueKey<String>(
        'historyMonthOption_${twoMonthsAgo.year}_${twoMonthsAgo.month}',
      ),
    );
    await tester.scrollUntilVisible(
      monthOption,
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(monthOption);
    await tester.pumpAndSettle();

    expect(
      find.text(DateFormat.yMMMM().format(twoMonthsAgo)),
      findsWidgets,
    );

    final monthlyScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Freelance'),
      300,
      scrollable: monthlyScrollable,
    );
    await tester.pumpAndSettle();

    expect(find.text('Freelance'), findsOneWidget);
    expect(find.text('Salary'), findsNothing);
  });

  testWidgets('filters the selected month by activity type', (tester) async {
    final now = DateTime.now();

    await financeModel.replaceAllData(
      incomes: [
        TransactionItem(
          name: 'Salary',
          amount: 5000,
          icon: Icons.attach_money,
          createdAt: DateTime(now.year, now.month, 1, 9),
          frequency: IncomeFrequency.monthly,
          incomeDate: DateTime(now.year, now.month, 10, 9),
        ),
      ],
      expenses: [
        ExpenseItem(
          name: 'Rent',
          monthlyPayment: 1200,
          icon: Icons.home,
          createdAt: DateTime(now.year, now.month, 5, 9),
        ),
      ],
      savings: [
        SavingItem(
          name: 'Emergency Fund',
          monthlyContribution: 300,
          icon: Icons.savings,
          createdAt: DateTime(now.year, now.month, 8, 9),
        ),
      ],
      deletedItems: const [],
    );

    await tester.pumpWidget(
      createTestableWidget(
        child: const MonthlyHistoryScreen(),
        financeModel: financeModel,
        localStorageService: localStorageService,
      ),
    );
    await tester.pumpAndSettle();

    final monthlyScrollable = find.byType(Scrollable).first;
    await tester.tap(
      find.byKey(const ValueKey<String>('historyMonthFilter_income')),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Salary'),
      300,
      scrollable: monthlyScrollable,
    );
    await tester.pumpAndSettle();

    expect(find.text('Salary'), findsOneWidget);
    expect(find.text('Rent'), findsNothing);
    expect(find.text('Emergency Fund'), findsNothing);

    await tester.fling(monthlyScrollable, const Offset(0, 1000), 1200);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('historyMonthFilter_saving')),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Emergency Fund'),
      300,
      scrollable: monthlyScrollable,
    );
    await tester.pumpAndSettle();

    expect(find.text('Salary'), findsNothing);
    expect(find.text('Rent'), findsNothing);
    expect(find.text('Emergency Fund'), findsOneWidget);
  });

  testWidgets('closing the active month advances history into the next month',
      (tester) async {
    final now = DateTime.now();
    final activeMonth = DateTime(now.year, now.month, 1);
    final nextMonth = DateTime(now.year, now.month + 1, 1);

    await financeModel.replaceAllData(
      incomes: [
        TransactionItem(
          name: 'Salary',
          amount: 5000,
          icon: Icons.attach_money,
          createdAt: DateTime(activeMonth.year, activeMonth.month, 1, 9),
          frequency: IncomeFrequency.monthly,
          incomeDate: DateTime(activeMonth.year, activeMonth.month, 10, 9),
        ),
      ],
      expenses: const [],
      savings: const [],
      deletedItems: const [],
      activeFinanceMonth: activeMonth,
    );

    await tester.pumpWidget(
      createTestableWidget(
        child: const MonthlyHistoryScreen(),
        financeModel: financeModel,
        localStorageService: localStorageService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Active finance month'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('closeActiveMonthButton')),
        findsOneWidget);

    await tester
        .tap(find.byKey(const ValueKey<String>('closeActiveMonthButton')));
    await tester.pumpAndSettle();

    expect(find.text('Close current month?'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(financeModel.activeFinanceMonth, nextMonth);
    expect(find.text(DateFormat.yMMMM().format(nextMonth)), findsWidgets);
    expect(find.textContaining('is now active.'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();

    expect(find.text('Closed month snapshot'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('closeActiveMonthButton')),
        findsNothing);
  });
}
