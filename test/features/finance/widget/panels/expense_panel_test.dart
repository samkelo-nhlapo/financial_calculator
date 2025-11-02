// test/features/finance/widget/panels/expense_panel_test.dart

import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/widgets/panels/expense_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// The Slidable import is no longer needed as the widget doesn't use it.
// import 'package:flutter_slidable/flutter_slidable.dart';

import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  // This helper is correct and provides the necessary context.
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

  final List<ExpenseItem> sampleExpenses = [
    ExpenseItem(
      name: 'Rent',
      monthlyPayment: 1000,
      icon: Icons.house,
    ),
    ExpenseItem(
      name: 'Groceries',
      monthlyPayment: 400,
      icon: Icons.shopping_cart,
    ),
  ];

  group('ExpensePanel Widget Tests', () {
    testWidgets('should display title and message when no expenses are present', (WidgetTester tester) async {
      await tester.pumpWidget(createTestableWidget(
        ExpensePanel(expenses: const [], onAdd: () {}, onDelete: (_) {}, onEdit: (_) {}),
      ));

      // The ExpansionTile is collapsed by default, so we need to expand it.
      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();

      expect(find.text(l10n.expenses), findsOneWidget);
      expect(find.byIcon(Icons.add_circle), findsOneWidget);
      // SOLUTION: Match the exact text from your widget implementation.
      expect(find.text('No expenses added yet.'), findsOneWidget);
    });

    testWidgets('should display a list of expenses when data is provided', (WidgetTester tester) async {
      await tester.pumpWidget(createTestableWidget(
        ExpensePanel(expenses: sampleExpenses, onAdd: () {}, onDelete: (_) {}, onEdit: (_) {}),
      ));

      // Expand the tile to see the children
      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();

      expect(find.text('Rent'), findsOneWidget);
      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('No expenses added yet.'), findsNothing);
    });

    testWidgets('should call onAdd callback when the Add button is tapped', (WidgetTester tester) async {
      bool wasOnAddCalled = false;
      await tester.pumpWidget(createTestableWidget(
        ExpensePanel(
          expenses: const [],
          onAdd: () => wasOnAddCalled = true,
          onDelete: (_) {},
          onEdit: (_) {},
        ),
      ));

      // The "Add" button is always visible in the ExpansionTile header.
      await tester.tap(find.byIcon(Icons.add_circle));
      await tester.pump();

      expect(wasOnAddCalled, isTrue);
    });

    testWidgets('should call onEdit callback when the edit icon is tapped', (WidgetTester tester) async {
      ExpenseItem? editedItem;
      await tester.pumpWidget(createTestableWidget(
        ExpensePanel(
          expenses: sampleExpenses,
          onAdd: () {},
          onDelete: (_) {},
          onEdit: (item) => editedItem = item,
        ),
      ));

      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();

      // SOLUTION: Find the specific IconButton for editing within the 'Rent' item's row.
      final editIconFinder = find.descendant(
        of: find.ancestor(of: find.text('Rent'), matching: find.byType(ListTile)),
        matching: find.byIcon(Icons.edit),
      );

      expect(editIconFinder, findsOneWidget);
      await tester.tap(editIconFinder);
      await tester.pump();

      expect(editedItem, isNotNull);
      expect(editedItem?.name, 'Rent');
    });

    testWidgets('should call onDelete callback when the delete icon is tapped', (WidgetTester tester) async {
      ExpenseItem? deletedItem;
      await tester.pumpWidget(createTestableWidget(
        ExpensePanel(
          expenses: sampleExpenses,
          onAdd: () {},
          onDelete: (item) => deletedItem = item,
          onEdit: (_) {},
        ),
      ));

      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();

      // SOLUTION: Find the specific delete icon for the 'Groceries' item.
      final deleteIconFinder = find.descendant(
        of: find.ancestor(of: find.text('Groceries'), matching: find.byType(ListTile)),
        matching: find.byIcon(Icons.delete),
      );

      expect(deleteIconFinder, findsOneWidget);
      await tester.tap(deleteIconFinder);
      await tester.pump();

      expect(deletedItem, isNotNull);
      expect(deletedItem?.name, 'Groceries');
    });
  });
}
