// test/features/finance/widget/screens/expense_screen_test.dart
import 'dart:collection';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'expense_screen_test.mocks.dart';

import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/features/finance/screens/expense_screen.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Helper function remains the same
Widget createTestableWidget({
  required Widget child,
  required FinanceModel financeModel,
  required ThemeService themeService,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: themeService),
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

@GenerateMocks([FinanceModel])
void main() {
  // --- FINAL FIX PART 1: Initialize Binding ---
  // This is crucial for tests that interact with engine services like SharedPreferences.
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockFinanceModel mockFinanceModel;
  late ThemeService mockThemeService;

  // --- FINAL FIX PART 2: Move everything into a synchronous setUp ---
  // The async part will be handled inside using `Future.sync` which is more robust
  // in test environments.
  setUp(() async { // Make setUp async again
    // ARRANGE: Set up all dependencies and mocks from scratch for each test.
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();
    mockThemeService = ThemeService(sharedPreferences);
    mockFinanceModel = MockFinanceModel();

    // ACT: Define ALL default behaviors for the mock immediately after creation.
    // This ensures no part of the test runner can access the mock before it's ready.
    when(mockFinanceModel.isLoading).thenReturn(false);
    when(mockFinanceModel.loadAllData()).thenAnswer((_) async {
      final listener = verify(mockFinanceModel.addListener(captureAny)).captured.first;
      listener();
    });

    when(mockFinanceModel.incomes).thenReturn(UnmodifiableListView<TransactionItem>([]));
    when(mockFinanceModel.expenses).thenReturn(UnmodifiableListView<ExpenseItem>([]));
    when(mockFinanceModel.savings).thenReturn(UnmodifiableListView<SavingItem>([]));
    when(mockFinanceModel.deletedItems).thenReturn(UnmodifiableListView<DeletedItem>([]));
  });

  group('ExpenseScreen Widget Tests', () {
    testWidgets('should display a list of expenses from the model',
            (WidgetTester tester) async {
          // ARRANGE:
          final mockExpense = ExpenseItem(
            name: 'Mock Rent',
            monthlyPayment: 1200,
            icon: Icons.home,
          );

          // Override the default stub from setUp with test-specific data.
          when(mockFinanceModel.expenses).thenReturn(UnmodifiableListView([mockExpense]));


          // ACT:
          await tester.pumpWidget(createTestableWidget(
            child: const ExpenseScreen(),
            financeModel: mockFinanceModel,
            themeService: mockThemeService,
          ));

          // Let the widget tree fully build and settle.
          await tester.pumpAndSettle();

          await tester.pump();

          // ASSERT:
          expect(find.text('Mock Rent'), findsOneWidget);
          expect(find.textContaining('1,200.00'), findsOneWidget);
          verify(mockFinanceModel.loadAllData()).called(1);
        });
  });
}

