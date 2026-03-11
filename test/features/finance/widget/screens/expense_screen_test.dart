import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/features/finance/screens/expense_screen.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../test_helpers/mock_services.dart';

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

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();
    themeService = ThemeService(sharedPreferences);
    localStorageService = LocalStorageService(sharedPreferences);
  });

  group('ExpenseScreen Widget Tests', () {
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
        child: const ExpenseScreen(),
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
  });
}
