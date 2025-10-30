import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/widgets/dialogs/themed_app_bar.dart';
import 'package:financial_calculator/features/finance/screens/expense_screen.dart';
import 'package:financial_calculator/features/finance/widgets/dialogs/category_selection_dialog.dart';
import 'package:financial_calculator/';
import 'package:financial_calculator/features/finance/widgets/panels/expense_panel.dart';
import 'package:financial_calculator/features/finance/widgets/panels/income_panel.dart';
import 'package:financial_calculator/features/finance/widgets/panels/saving_panel.dart';
import 'package:financial_calculator/features/finance/widgets/result_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Creates a testable app environment that provides the necessary MaterialApp
/// and ChangeNotifierProvider for the ThemeService.
class TestApp extends StatelessWidget {
  final Widget child;
  final ThemeService themeService;

  const TestApp({
    super.key,
    required this.child,
    required this.themeService,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: themeService,
      child: MaterialApp(
        home: child,
      ),
    );
  }
}

void main() {
  late ThemeService themeService;

  // This setup runs before each test to ensure a clean state.
  setUp(() async {
    // We need to mock SharedPreferences for tests because it uses platform channels.
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    themeService = ThemeService(prefs);
  });

  group('ExpenseScreen Widget Tests', () {
    testWidgets('should render all initial UI components correctly', (WidgetTester tester) async {
      // ARRANGE: Build the ExpenseScreen within our test wrapper.
      await tester.pumpWidget(TestApp(themeService: themeService, child: const ExpenseScreen()));
      await tester.pumpAndSettle(); // Wait for all animations and async tasks to complete.

      // ASSERT: Verify that all the main widgets are on the screen.
      expect(find.byType(ThemedAppBar), findsOneWidget);
      expect(find.byType(ResultCard), findsOneWidget);
      expect(find.byType(IncomePanel), findsOneWidget);
      expect(find.byType(ExpensePanel), findsOneWidget);
      expect(find.byType(SavingPanel), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('should display initial financial values as 0.00', (WidgetTester tester) async {
      // ARRANGE
      await tester.pumpWidget(TestApp(themeService: themeService, child: const ExpenseScreen()));
      await tester.pumpAndSettle();

      // ACT: Find the ResultCard, as it contains the values we want to check.
      final resultCard = tester.widget<ResultCard>(find.byType(ResultCard));

      // ASSERT: Check that all initial financial values are 0.
      expect(resultCard.totalIncome, 0.0);
      expect(resultCard.totalExpenses, 0.0);
      expect(resultCard.totalSavings, 0.0);
      expect(resultCard.disposableIncome, 0.0);
    });

    testWidgets('should open CategorySelectionDialog when FAB is tapped', (WidgetTester tester) async {
      // ARRANGE
      await tester.pumpWidget(TestApp(themeService: themeService, child: const ExpenseScreen()));
      await tester.pumpAndSettle();

      // First, confirm the dialog is not on screen.
      expect(find.byType(CategorySelectionDialog), findsNothing);

      // ACT: Find the FloatingActionButton and tap it.
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle(); // Wait for the dialog to animate in.

      // ASSERT: Verify that the CategorySelectionDialog is now visible.
      expect(find.byType(CategorySelectionDialog), findsOneWidget);
      // You can also check for specific text inside the dialog.
      expect(find.text('Add New Item'), findsOneWidget);
      expect(find.text('Income'), findsOneWidget);
      expect(find.text('Expense'), findsOneWidget);
      expect(find.text('Saving'), findsOneWidget);
    });
  });
}
