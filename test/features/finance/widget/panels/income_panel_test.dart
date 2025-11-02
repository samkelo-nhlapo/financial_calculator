// test/features/finance/widget/panels/income_panel_test.dart

import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/widgets/panels/income_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Slidable is not used in the widget, so the import is not needed.
// import 'package:flutter_slidable/flutter_slidable.dart';

import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  // This helper correctly provides the necessary localization context.
  Widget createTestableWidget(Widget child) {
    return MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
      ],
      home: Scaffold(
        body: ListView(
          children: [child],
        ),
      ),
    );
  }

  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  final List<TransactionItem> sampleIncomes = [
    TransactionItem(name: 'Salary', amount: 5000, icon: Icons.work),
    TransactionItem(name: 'Freelance', amount: 750, icon: Icons.web),
  ];

  group('IncomePanel Widget Tests', () {
    testWidgets('should display title, button, and empty message when no incomes are present', (WidgetTester tester) async {
      await tester.pumpWidget(createTestableWidget(
        IncomePanel(incomes: const [], onAdd: () {}, onDelete: (_) {}, onEdit: (_) {}),
      ));

      // The ExpansionTile is collapsed by default, so we must expand it to see its children.
      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();

      // ASSERT: Find widgets based on the actual implementation.
      expect(find.text(l10n.income), findsOneWidget);
      expect(find.byIcon(Icons.add_circle), findsOneWidget);
      // SOLUTION: Match the exact text from your widget's code.
      expect(find.text('No income items yet.'), findsOneWidget);
    });

    testWidgets('should display a list of incomes when data is provided', (WidgetTester tester) async {
      await tester.pumpWidget(createTestableWidget(
        IncomePanel(incomes: sampleIncomes, onAdd: () {}, onDelete: (_) {}, onEdit: (_) {}),
      ));

      // Expand the tile to see the items.
      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();

      // ASSERT: Verify both income items are displayed.
      expect(find.text('Salary'), findsOneWidget);
      expect(find.text('Freelance'), findsOneWidget);
      expect(find.text('No income items yet.'), findsNothing);
    });

    testWidgets('should call onAdd callback when the Add button is tapped', (WidgetTester tester) async {
      bool wasOnAddCalled = false;
      await tester.pumpWidget(createTestableWidget(
        IncomePanel(
          incomes: const [],
          onAdd: () => wasOnAddCalled = true,
          onDelete: (_) {},
          onEdit: (_) {},
        ),
      ));

      // The Add button is always visible in the header.
      await tester.tap(find.byIcon(Icons.add_circle));
      await tester.pump();

      expect(wasOnAddCalled, isTrue);
    });

    testWidgets('should call onEdit callback when the edit icon is tapped', (WidgetTester tester) async {
      TransactionItem? editedItem;
      await tester.pumpWidget(createTestableWidget(
        IncomePanel(
          incomes: sampleIncomes,
          onAdd: () {},
          onDelete: (_) {},
          onEdit: (item) => editedItem = item,
        ),
      ));

      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();

      // SOLUTION: Find the specific edit IconButton within the 'Salary' item's row.
      final editIconFinder = find.descendant(
        of: find.ancestor(of: find.text('Salary'), matching: find.byType(ListTile)),
        matching: find.byIcon(Icons.edit),
      );

      expect(editIconFinder, findsOneWidget);
      await tester.tap(editIconFinder);
      await tester.pump();

      expect(editedItem, isNotNull);
      expect(editedItem?.name, 'Salary');
    });

    testWidgets('should call onDelete callback when the delete icon is tapped', (WidgetTester tester) async {
      TransactionItem? deletedItem;
      await tester.pumpWidget(createTestableWidget(
        IncomePanel(
          incomes: sampleIncomes,
          onAdd: () {},
          onDelete: (item) => deletedItem = item,
          onEdit: (_) {},
        ),
      ));

      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();

      // SOLUTION: Find the specific delete IconButton within the 'Freelance' item's row.
      final deleteIconFinder = find.descendant(
        of: find.ancestor(of: find.text('Freelance'), matching: find.byType(ListTile)),
        matching: find.byIcon(Icons.delete),
      );

      expect(deleteIconFinder, findsOneWidget);
      await tester.tap(deleteIconFinder);
      await tester.pump();

      expect(deletedItem, isNotNull);
      expect(deletedItem?.name, 'Freelance');
    });
  });
}
