import 'package:financial_calculator/features/finance/widgets/dialogs/add_item_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

  await tester.tap(find.text('Show Dialog'));
  await tester.pumpAndSettle();
}

void main() {
  // Define a constant locale for testing consistency.
  const String testLocale = 'en_US';

  group('AddItemDialog', () {
    testWidgets('should display correct title and fields', (WidgetTester tester) async {
      await pumpDialog(
        tester,
        dialog: AddItemDialog(
          title: 'Add New Item',
          onSave: (name, amount) {},
          locale: testLocale, // FIX: Added required locale
        ),
      );

      expect(find.text('Add New Item'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Name'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Amount'), findsOneWidget);
    });

    testWidgets('should show validation errors for empty fields', (WidgetTester tester) async {
      await pumpDialog(
        tester,
        dialog: AddItemDialog(
          title: 'Test Validation',
          onSave: (name, amount) {},
          locale: testLocale, // FIX: Added required locale
        ),
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'SAVE'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a name.'), findsOneWidget);
      expect(find.text('Please enter an amount.'), findsOneWidget);
    });

    testWidgets('should call onSave with correct data on valid submission', (WidgetTester tester) async {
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
          locale: testLocale, // FIX: Added required locale
        ),
      );

      await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Salary');
      // Note: Use a '.' for the decimal separator as we are using the 'en_US' locale
      await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '5000.0');
      await tester.tap(find.widgetWithText(ElevatedButton, 'SAVE'));
      await tester.pumpAndSettle();

      // Verify the dialog is closed and the callback was triggered with the correct data
      expect(find.byType(AddItemDialog), findsNothing);
      expect(savedName, 'Salary');
      expect(savedAmount, 5000.0);
    });

    testWidgets('should close when Cancel is tapped', (WidgetTester tester) async {
      bool onSaveCalled = false;
      await pumpDialog(
        tester,
        dialog: AddItemDialog(
          title: 'Test Cancel',
          onSave: (name, amount) {
            onSaveCalled = true;
          },
          locale: testLocale, // FIX: Added required locale
        ),
      );

      await tester.tap(find.widgetWithText(TextButton, 'CANCEL'));
      await tester.pumpAndSettle();

      // Verify the dialog is closed and the onSave callback was NOT triggered
      expect(find.byType(AddItemDialog), findsNothing);
      expect(onSaveCalled, isFalse, reason: 'onSave should not be called when cancelling');
    });
  });
}
