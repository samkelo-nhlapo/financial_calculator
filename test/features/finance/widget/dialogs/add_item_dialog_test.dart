// test/features/finance/widget/dialogs/add_item_dialog_test.dart

import 'package:financial_calculator/features/finance/widgets/dialogs/add_item_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Helper function to wrap the dialog in a MaterialApp for testing.
// It simplifies the test setup for each case.
Future<void> pumpDialog(WidgetTester tester, {required Widget dialog}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return Center(
              child: TextButton(
                child: const Text('Show Dialog'),
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (BuildContext context) => dialog,
                  );
                },
              ),
            );
          },
        ),
      ),
    ),
  );

  // Open the dialog
  await tester.tap(find.text('Show Dialog'));
  await tester.pumpAndSettle();
}

void main() {
  group('AddItemDialog', () {
    testWidgets('should display correct title and fields', (WidgetTester tester) async {
      // ARRANGE & ACT
      await pumpDialog(
        tester,
        // --- FIX: Use the correct constructor with title and onSave ---
        dialog: AddItemDialog(
          title: 'Add New Item',
          onSave: (name, amount) {}, // Provide a dummy onSave function
        ),
      );

      // ASSERT
      expect(find.text('Add New Item'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Name'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Amount'), findsOneWidget);
    });

    testWidgets('should show validation errors for empty fields', (WidgetTester tester) async {
      // ARRANGE & ACT
      await pumpDialog(
        tester,
        dialog: AddItemDialog(
          title: 'Test Validation',
          onSave: (name, amount) {},
        ),
      );

      // ACT: Tap save without entering any text
      await tester.tap(find.widgetWithText(ElevatedButton, 'SAVE'));
      await tester.pumpAndSettle();

      // ASSERT
      expect(find.text('Please enter a name.'), findsOneWidget);
      expect(find.text('Please enter an amount.'), findsOneWidget);
    });

    testWidgets('should call onSave with correct data on valid submission', (WidgetTester tester) async {
      // ARRANGE
      String? savedName;
      double? savedAmount;

      await pumpDialog(
        tester,
        dialog: AddItemDialog(
          title: 'Test Save',
          onSave: (name, amount) {
            savedName = name;
            savedAmount = amount;
          },
        ),
      );

      // ACT: Enter text and tap save
      await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Salary');
      await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '5000');
      await tester.tap(find.widgetWithText(ElevatedButton, 'SAVE'));
      await tester.pumpAndSettle();

      // ASSERT
      // The dialog should be closed
      expect(find.byType(AddItemDialog), findsNothing);
      // The callback should have been called with the correct values
      expect(savedName, 'Salary');
      expect(savedAmount, 5000.0);
    });

    testWidgets('should close when Cancel is tapped', (WidgetTester tester) async {
      // ARRANGE
      bool onSaveCalled = false;
      await pumpDialog(
        tester,
        dialog: AddItemDialog(
          title: 'Test Cancel',
          onSave: (name, amount) {
            onSaveCalled = true;
          },
        ),
      );

      // ACT: Tap the cancel button
      await tester.tap(find.widgetWithText(TextButton, 'CANCEL'));
      await tester.pumpAndSettle();

      // ASSERT
      expect(find.byType(AddItemDialog), findsNothing);
      expect(onSaveCalled, isFalse, reason: 'onSave should not be called when cancelling');
    });
  });
}
