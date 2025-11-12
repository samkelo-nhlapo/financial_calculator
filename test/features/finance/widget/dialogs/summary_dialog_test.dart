// test/features/finance/widget/dialogs/summary_dialog_test.dart

import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/widgets/dialogs/summary_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Helper function to wrap the dialog in a MaterialApp for testing.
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

    // Show the dialog and wait for it to settle.
    await tester.tap(find.text('Show Dialog'));
    await tester.pumpAndSettle();
  }

  // ARRANGE: Create sample data that will be used across tests.
  // --- FIX: Use the correct, concrete types for the lists ---
  final List<TransactionItem> sampleIncomes = [
    TransactionItem(name: 'Salary', amount: 5000, icon: Icons.work),
  ];
  final List<ExpenseItem> sampleExpenses = [];
  final List<SavingItem> sampleSavings = [];

  group('SummaryDialog Tests', () {
    testWidgets('should display all titles and totals correctly', (WidgetTester tester) async {
      // ACT: Show the dialog with sample data.
      await showTestDialog(
        tester,
        SummaryDialog(
          incomes: sampleIncomes,
          expenses: sampleExpenses,
          savings: sampleSavings,
          // --- FIX: Add the required 'deletedItems' parameter ---
          deletedItems: const [], // Provide an empty list for this test
        ),
      );

      // ASSERT: Verify all the high-level components are visible.
      expect(find.text('Financial Summary'), findsOneWidget, reason: "Dialog title should be present");

      // Find the text within the ExpansionTile titles
      expect(find.textContaining('Total Income'), findsOneWidget);
      expect(find.textContaining('Total Expenses'), findsOneWidget);
      expect(find.textContaining('Total Savings'), findsOneWidget);
      expect(find.textContaining('Disposable Income'), findsOneWidget);

      // Verify amounts are also displayed (using textContaining for format flexibility)
      // The dialog now calculates totals itself, so 5000 - 0 = 5000.
      expect(find.textContaining('5,000.00'), findsWidgets, reason: "Income and Disposable should show 5,000");

      // Verify the close button
      expect(find.text('CLOSE'), findsOneWidget);
    });

    testWidgets('should display items when an ExpansionTile is tapped', (WidgetTester tester) async {
      // ACT
      await showTestDialog(
        tester,
        SummaryDialog(
          incomes: sampleIncomes,
          expenses: sampleExpenses,
          savings: sampleSavings,
          // --- FIX: Add the required 'deletedItems' parameter ---
          deletedItems: const [],
        ),
      );

      // ASSERT: The item is not visible initially because the tile is collapsed.
      expect(find.text('Salary'), findsNothing);

      // ACT: Tap the "Total Income" expansion tile to open it.
      await tester.tap(find.textContaining('Total Income'));
      await tester.pumpAndSettle(); // Wait for animation

      // ASSERT: The item inside the tile is now visible.
      expect(find.text('Salary'), findsOneWidget, reason: "The 'Salary' item should be visible after expanding");
    });

    testWidgets('should display "No items" message for empty categories', (WidgetTester tester) async {
      // ACT
      await showTestDialog(
        tester,
        SummaryDialog(
          incomes: sampleIncomes,
          expenses: sampleExpenses, // This list is empty
          savings: sampleSavings,
          // --- FIX: Add the required 'deletedItems' parameter ---
          deletedItems: const [],
        ),
      );

      // ACT: Tap the "Total Expenses" expansion tile.
      await tester.tap(find.textContaining('Total Expenses'));
      await tester.pumpAndSettle();

      // ASSERT: The "No items" message should now be visible.
      expect(find.text('No items in this category.'), findsOneWidget);
    });

    testWidgets('should close when the CLOSE button is tapped', (WidgetTester tester) async {
      // ACT
      await showTestDialog(
        tester,
        const SummaryDialog(
          incomes: [],
          expenses: [],
          savings: [],
          // --- FIX: Add the required 'deletedItems' parameter ---
          deletedItems: [],
        ),
      );

      // ASSERT: Dialog is visible before the tap.
      expect(find.byType(SummaryDialog), findsOneWidget);

      // ACT: Tap the close button.
      await tester.tap(find.text('CLOSE'));
      await tester.pumpAndSettle();

      // ASSERT: The dialog is no longer on screen.
      expect(find.byType(SummaryDialog), findsNothing);
    });
  });
}
