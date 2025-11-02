// test/features/finance/widget/panels/saving_panel_test.dart

import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/widgets/panels/saving_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// These imports are correct for handling localization in tests.
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// Helper function to provide the required AppLocalizations for the test.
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
    home: Scaffold(body: ListView(children: [child])),
  );
}

void main() {
  // ARRANGE: Create sample data for the tests.
  // FIX: Removed the 'targetAmount' parameter from the constructor call
  // as it is not a valid constructor parameter for SavingItem.
  final List<SavingItem> sampleSavings = [
    SavingItem(
      name: 'Emergency Fund',
      monthlyContribution: 250,
      icon: Icons.emergency,
    ),
    SavingItem(
      name: 'New Car',
      monthlyContribution: 300,
      icon: Icons.directions_car,
    ),
  ];

  group('SavingPanel Widget Tests', () {
    testWidgets('should display title and Add button, with items initially hidden', (WidgetTester tester) async {
      // ARRANGE
      await tester.pumpWidget(createTestableWidget(
        SavingPanel(savings: sampleSavings, onAdd: () {}, onDelete: (_) {}, onEdit: (_) {}),
      ));

      // ASSERT: Header elements are visible
      expect(find.text('Savings'), findsOneWidget);
      expect(find.byIcon(Icons.add_circle), findsOneWidget);

      // ASSERT: The saving items themselves are NOT visible because the ExpansionTile is collapsed.
      expect(find.text('Emergency Fund'), findsNothing);
      expect(find.text('New Car'), findsNothing);
    });

    testWidgets('should display items after the ExpansionTile is tapped', (WidgetTester tester) async {
      // ARRANGE
      await tester.pumpWidget(createTestableWidget(
        SavingPanel(savings: sampleSavings, onAdd: () {}, onDelete: (_) {}, onEdit: (_) {}),
      ));

      // ACT: Tap the 'Savings' title to expand the tile.
      await tester.tap(find.text('Savings'));
      await tester.pumpAndSettle(); // Wait for animation to complete.

      // ASSERT: Now the saving items are visible.
      expect(find.text('Emergency Fund'), findsOneWidget);
      expect(find.text('New Car'), findsOneWidget);
    });

    testWidgets('should call onAdd callback when the Add button is tapped', (WidgetTester tester) async {
      // ARRANGE
      bool wasOnAddCalled = false;
      await tester.pumpWidget(createTestableWidget(
        SavingPanel(savings: const [], onAdd: () => wasOnAddCalled = true, onDelete: (_) {}, onEdit: (_) {}),
      ));

      // ACT: Tap the add icon.
      await tester.tap(find.byIcon(Icons.add_circle));
      await tester.pump();

      // ASSERT
      expect(wasOnAddCalled, isTrue);
    });

    testWidgets('should call onEdit callback when the Edit icon is tapped', (WidgetTester tester) async {
      // ARRANGE
      SavingItem? editedItem;
      await tester.pumpWidget(createTestableWidget(
        SavingPanel(savings: sampleSavings, onAdd: () {}, onDelete: (_) {}, onEdit: (item) => editedItem = item),
      ));

      // ACT:
      // 1. Expand the tile.
      await tester.tap(find.text('Savings'));
      await tester.pumpAndSettle();

      // 2. Find the Edit button associated with the 'Emergency Fund' item.
      final editButton = find.descendant(
        of: find.ancestor(of: find.text('Emergency Fund'), matching: find.byType(ListTile)),
        matching: find.byIcon(Icons.edit),
      );
      expect(editButton, findsOneWidget);
      await tester.tap(editButton);
      await tester.pump();

      // ASSERT
      expect(editedItem, isNotNull);
      expect(editedItem?.name, 'Emergency Fund');
    });

    testWidgets('should call onDelete callback when the Delete icon is tapped', (WidgetTester tester) async {
      // ARRANGE
      SavingItem? deletedItem;
      await tester.pumpWidget(createTestableWidget(
        SavingPanel(savings: sampleSavings, onAdd: () {}, onDelete: (item) => deletedItem = item, onEdit: (_) {}),
      ));

      // ACT:
      // 1. Expand the tile.
      await tester.tap(find.text('Savings'));
      await tester.pumpAndSettle();

      // 2. Find the Delete button associated with the 'New Car' item.
      final deleteButton = find.descendant(
        of: find.ancestor(of: find.text('New Car'), matching: find.byType(ListTile)),
        matching: find.byIcon(Icons.delete),
      );
      expect(deleteButton, findsOneWidget);
      await tester.tap(deleteButton);
      await tester.pump();

      // ASSERT
      expect(deletedItem, isNotNull);
      expect(deletedItem?.name, 'New Car');
    });
  });
}
