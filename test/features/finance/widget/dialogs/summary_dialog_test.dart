import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/widgets/dialogs/summary_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> showTestDialog(WidgetTester tester, Widget dialog) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              child: const Text('Show Dialog'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => dialog,
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show Dialog'));
    await tester.pumpAndSettle();
  }

  final List<TransactionItem> sampleIncomes = [
    TransactionItem(name: 'Salary', amount: 5000, icon: Icons.work),
  ];
  final List<ExpenseItem> sampleExpenses = [];
  final List<SavingItem> sampleSavings = [];

  group('SummaryDialog Tests', () {
    testWidgets('should display all titles and totals correctly', (WidgetTester tester) async {
      await showTestDialog(
        tester,
        SummaryDialog(
          incomes: sampleIncomes,
          expenses: sampleExpenses,
          savings: sampleSavings,
          deletedItems: const [],
        ),
      );

      expect(find.text('Financial Summary'), findsOneWidget, reason: "Dialog title should be present");

      expect(find.textContaining('Total Income'), findsOneWidget);
      expect(find.textContaining('Total Expenses'), findsOneWidget);
      expect(find.textContaining('Total Savings'), findsOneWidget);
      expect(find.textContaining('Disposable Income'), findsOneWidget);

      expect(find.textContaining('5,000.00'), findsWidgets, reason: "Income and Disposable should show 5,000");

      expect(find.text('CLOSE'), findsOneWidget);
    });

    testWidgets('should display items when an ExpansionTile is tapped', (WidgetTester tester) async {
      await showTestDialog(
        tester,
        SummaryDialog(
          incomes: sampleIncomes,
          expenses: sampleExpenses,
          savings: sampleSavings,
          deletedItems: const [],
        ),
      );

      expect(find.text('Salary'), findsNothing);

      await tester.tap(find.textContaining('Total Income'));
      await tester.pumpAndSettle();

      expect(find.text('Salary'), findsOneWidget, reason: "The 'Salary' item should be visible after expanding");
    });

    testWidgets('should display "No items" message for empty categories', (WidgetTester tester) async {
      await showTestDialog(
        tester,
        SummaryDialog(
          incomes: sampleIncomes,
          expenses: sampleExpenses,
          savings: sampleSavings,
          deletedItems: const [],
        ),
      );

      await tester.tap(find.textContaining('Total Expenses'));
      await tester.pumpAndSettle();

      expect(find.text('No items in this category.'), findsOneWidget);
    });

    testWidgets('should close when the CLOSE button is tapped', (WidgetTester tester) async {
      await showTestDialog(
        tester,
        const SummaryDialog(
          incomes: [],
          expenses: [],
          savings: [],
          deletedItems: [],
        ),
      );

      expect(find.byType(SummaryDialog), findsOneWidget);

      await tester.tap(find.text('CLOSE'));
      await tester.pumpAndSettle();

      expect(find.byType(SummaryDialog), findsNothing);
    });
  });
}
