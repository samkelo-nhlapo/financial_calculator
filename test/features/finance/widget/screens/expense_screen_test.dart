// test/features/finance/widget/screens/expense_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart'; // Import for MethodChannel

import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/core/widgets/themed_app_bar.dart';
import 'package:financial_calculator/features/finance/screens/expense_screen.dart';
import 'package:financial_calculator/features/finance/widgets/dialogs/add_item_dialog.dart';
import 'package:financial_calculator/features/finance/widgets/panels/expense_panel.dart';
import 'package:financial_calculator/features/finance/widgets/panels/income_panel.dart';
import 'package:financial_calculator/features/finance/widgets/panels/saving_panel.dart';
import 'package:financial_calculator/features/finance/widgets/result_card.dart';

// This helper is correct and provides a fully featured test environment.
Widget createTestableWidget({required Widget child, required ThemeService themeService}) {
  return ChangeNotifierProvider.value(
    value: themeService,
    child: MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
      ],
      home: child, // The screen itself is already a Scaffold.
    ),
  );
}

void main() {
  late ThemeService themeService;
  late AppLocalizations l10n;

  // SOLUTION: Add setup to mock the share_plus plugin channel.
  setUpAll(() {
    // This is the official way to mock platform channels for plugins like share_plus.
    TestWidgetsFlutterBinding.ensureInitialized();
    const MethodChannel('dev.fluttercommunity.plus/share').setMockMethodCallHandler((MethodCall methodCall) async {
      // We are only interested in the 'share' or 'shareFiles' calls.
      // We can just return 'success' or null to fake a successful share.
      if (methodCall.method == 'share' || methodCall.method == 'shareXFiles') {
        return null;
      }
    });
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    themeService = ThemeService(prefs);
    await themeService.loadTheme();
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  group('ExpenseScreen Widget Tests', () {
    testWidgets('should render all initial UI components correctly', (WidgetTester tester) async {
      // ARRANGE: Provide mock data for local storage to prevent loading errors.
      SharedPreferences.setMockInitialValues({
        'finance_data': '{"incomes":[],"expenses":[],"savings":[],"recentlyDeleted":[]}'
      });

      await tester.pumpWidget(createTestableWidget(themeService: themeService, child: const ExpenseScreen()));
      await tester.pumpAndSettle(); // Wait for data to load and UI to settle.

      // ASSERT
      expect(find.byType(ThemedAppBar), findsOneWidget);
      expect(find.byType(ResultCard), findsOneWidget);
      expect(find.byType(IncomePanel), findsOneWidget);
      expect(find.byType(ExpensePanel), findsOneWidget);
      expect(find.byType(SavingPanel), findsOneWidget);
      expect(find.byIcon(Icons.add_circle), findsNWidgets(3));
    });

    testWidgets('should display initial disposable income correctly', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'finance_data': '{"incomes":[],"expenses":[],"savings":[],"recentlyDeleted":[]}'
      });

      await tester.pumpWidget(createTestableWidget(themeService: themeService, child: const ExpenseScreen()));
      await tester.pumpAndSettle();

      final resultCardTextFinder = find.descendant(
        of: find.byType(ResultCard),
        matching: find.textContaining(RegExp(r'0\.00')),
      );
      expect(resultCardTextFinder, findsOneWidget, reason: "ResultCard should display an initial value of 0.00");
    });

    testWidgets('should open AddItemDialog when Income panel "Add" button is tapped', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'finance_data': '{"incomes":[],"expenses":[],"savings":[],"recentlyDeleted":[]}'
      });

      await tester.pumpWidget(createTestableWidget(themeService: themeService, child: const ExpenseScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(AddItemDialog), findsNothing, reason: "Dialog should not be visible initially");

      final incomeAddButton = find.descendant(
        of: find.byType(IncomePanel),
        matching: find.byIcon(Icons.add_circle),
      );

      expect(incomeAddButton, findsOneWidget);
      await tester.tap(incomeAddButton);
      await tester.pumpAndSettle();

      expect(find.byType(AddItemDialog), findsOneWidget, reason: "Dialog should now be visible");
      expect(find.text(l10n.addIncome), findsOneWidget, reason: "Dialog title should be 'Add Income'");
    });
  });
}
