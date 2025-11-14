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
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockFinanceModel mockFinanceModel;
  late ThemeService mockThemeService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();
    mockThemeService = ThemeService(sharedPreferences);
    mockFinanceModel = MockFinanceModel();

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
          final mockExpense = ExpenseItem(
            name: 'Mock Rent',
            monthlyPayment: 1200,
            icon: Icons.home,
          );

          when(mockFinanceModel.expenses).thenReturn(UnmodifiableListView([mockExpense]));


          await tester.pumpWidget(createTestableWidget(
            child: const ExpenseScreen(),
            financeModel: mockFinanceModel,
            themeService: mockThemeService,
          ));

          await tester.pumpAndSettle();

          await tester.pump();

          expect(find.text('Mock Rent'), findsOneWidget);
          expect(find.textContaining('1,200.00'), findsOneWidget);
          verify(mockFinanceModel.loadAllData()).called(1);
        });
  });
}
