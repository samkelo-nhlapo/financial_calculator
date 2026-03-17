import 'package:financial_calculator/app.dart';
import 'package:financial_calculator/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first launch flow updates settings and adds income', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      buildProviders(prefs, const FinancialCalculatorApp()),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Financial Calculator'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Recurring Income Reminder'), findsOneWidget);
    expect(find.text('Export Backup'), findsOneWidget);
    expect(find.text('Restore Backup'), findsOneWidget);

    await tester.tap(find.text('Default Currency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Euro'));
    await tester.pumpAndSettle();

    expect(prefs.getString('preferred_currency_code'), 'EUR');
    expect(find.text('Euro (EUR)'), findsOneWidget);

    await tester.tap(find.text('Recurring Income Reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 days before'));
    await tester.pumpAndSettle();

    expect(find.text('5 days before you get paid'), findsOneWidget);
    expect(prefs.getInt('recurring_income_reminder_days'), 5);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add Income'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Salary');
    await tester.enterText(find.byType(TextFormField).at(1), '5000');
    await tester.tap(find.text('SAVE'));
    await tester.pumpAndSettle();

    expect(find.text('Salary'), findsOneWidget);

    final amountText = tester.widget<Text>(
      find.byKey(const Key('result_card_amount')),
    );
    final normalizedDigits =
        (amountText.data ?? '').replaceAll(RegExp(r'\D'), '');
    expect(normalizedDigits, anyOf('5000', '500000'));
    expect(amountText.data, anyOf(contains('EUR'), contains('€')));
  });
}
