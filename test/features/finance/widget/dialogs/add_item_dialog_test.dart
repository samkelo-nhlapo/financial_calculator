import 'package:financial_calculator/features/finance/models/transaction_item.dart'; // Import the enum
import 'package:financial_calculator/features/finance/widgets/dialogs/add_item_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financial_calculator/l10n/app_localizations.dart'; // Import for l10n
import 'package:flutter_localizations/flutter_localizations.dart'; // Import for delegates

// Test pump helper that includes localizations
Future<void> pumpDialog(WidgetTester tester, {required Widget dialog}) async {
  await tester.pumpWidget(
    MaterialApp(
      // Add localizations delegates and support for them
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''), // English, no country code
      ],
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
  const String testLocale = 'en';

  group('AddItemDialog', () {
    testWidgets('should display correct title and fields', (WidgetTester tester) async {
      await pumpDialog(
        tester,
        dialog: AddItemDialog(
          title: 'Add New Item',
          // FIX: Update onSave signature
          onSave: (name, amount, frequency, date) {},
          locale: testLocale,
        ),
      );

      expect(find.text('Add New Item'), findsOneWidget);
      // Use l10n keys for finding widgets to make tests more robust
      expect(find.bySemanticsLabel('Name'), findsOneWidget);
      expect(find.bySemanticsLabel('Amount'), findsOneWidget);
    });

    testWidgets('should show validation errors for empty fields', (WidgetTester tester) async {
      await pumpDialog(
        tester,
        dialog: AddItemDialog(
          title: 'Test Validation',
          // FIX: Update onSave signature
          onSave: (name, amount, frequency, date) {},
          locale: testLocale,
        ),
      );

      // Find the button by its text content, which is now uppercase
      await tester.tap(find.text('SAVE'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a name.'), findsOneWidget);
      expect(find.text('Please enter an amount.'), findsOneWidget);
    });

    testWidgets('should call onSave with correct data on valid submission', (WidgetTester tester) async {
      String? savedName;
      double? savedAmount;
      IncomeFrequency? savedFrequency;
      DateTime? savedDate;

      await pumpDialog(
        tester,
        dialog: AddItemDialog(
          title: 'Test Save',
          // FIX: Update onSave signature to capture all values
          onSave: (name, amount, frequency, date) {
            savedName = name;
            savedAmount = amount;
            savedFrequency = frequency;
            savedDate = date;
          },
          locale: testLocale,
        ),
      );

      await tester.enterText(find.bySemanticsLabel('Name'), 'Salary');
      await tester.enterText(find.bySemanticsLabel('Amount'), '5000.0');
      await tester.tap(find.text('SAVE'));
      await tester.pumpAndSettle();

      // Verify the dialog is closed and the callback was triggered with the correct data
      expect(find.byType(AddItemDialog), findsNothing);
      expect(savedName, 'Salary');
      expect(savedAmount, 5000.0);
      // Verify default values for the new parameters
      expect(savedFrequency, IncomeFrequency.none);
      expect(savedDate, isNull);
    });

    testWidgets('should close when Cancel is tapped', (WidgetTester tester) async {
      bool onSaveCalled = false;
      await pumpDialog(
        tester,
        dialog: AddItemDialog(
          title: 'Test Cancel',
          // FIX: Update onSave signature
          onSave: (name, amount, frequency, date) {
            onSaveCalled = true;
          },
          locale: testLocale,
        ),
      );

      await tester.tap(find.text('CANCEL'));
      await tester.pumpAndSettle();

      // Verify the dialog is closed and the onSave callback was NOT triggered
      expect(find.byType(AddItemDialog), findsNothing);
      expect(onSaveCalled, isFalse, reason: 'onSave should not be called when cancelling');
    });
  });
}
