import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/widgets/panels/saving_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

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
    testWidgets(
        'should display title and Add button, with items initially hidden',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestableWidget(
        SavingPanel(
            savings: sampleSavings,
            onAdd: () {},
            onDelete: (_) {},
            onEdit: (_) {}),
      ));

      expect(find.text('Savings'), findsOneWidget);
      expect(find.byIcon(Icons.add_circle), findsOneWidget);

      expect(find.text('Emergency Fund'), findsNothing);
      expect(find.text('New Car'), findsNothing);
    });

    testWidgets('should display items after the ExpansionTile is tapped',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestableWidget(
        SavingPanel(
            savings: sampleSavings,
            onAdd: () {},
            onDelete: (_) {},
            onEdit: (_) {}),
      ));

      await tester.tap(find.text('Savings'));
      await tester.pumpAndSettle();

      expect(find.text('Emergency Fund'), findsOneWidget);
      expect(find.text('New Car'), findsOneWidget);
    });

    testWidgets('should call onAdd callback when the Add button is tapped',
        (WidgetTester tester) async {
      bool wasOnAddCalled = false;
      await tester.pumpWidget(createTestableWidget(
        SavingPanel(
            savings: const [],
            onAdd: () => wasOnAddCalled = true,
            onDelete: (_) {},
            onEdit: (_) {}),
      ));

      await tester.tap(find.byIcon(Icons.add_circle));
      await tester.pump();

      expect(wasOnAddCalled, isTrue);
    });

    testWidgets('should call onEdit callback when the saving row is tapped',
        (WidgetTester tester) async {
      SavingItem? editedItem;
      await tester.pumpWidget(createTestableWidget(
        SavingPanel(
            savings: sampleSavings,
            onAdd: () {},
            onDelete: (_) {},
            onEdit: (item) => editedItem = item),
      ));

      await tester.tap(find.text('Savings'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Emergency Fund'));
      await tester.pump();

      expect(editedItem, isNotNull);
      expect(editedItem?.name, 'Emergency Fund');
    });

    testWidgets('should call onDelete callback when the Delete icon is tapped',
        (WidgetTester tester) async {
      SavingItem? deletedItem;
      await tester.pumpWidget(createTestableWidget(
        SavingPanel(
            savings: sampleSavings,
            onAdd: () {},
            onDelete: (item) => deletedItem = item,
            onEdit: (_) {}),
      ));

      await tester.tap(find.text('Savings'));
      await tester.pumpAndSettle();

      final deleteButton = find.descendant(
        of: find.ancestor(
            of: find.text('New Car'), matching: find.byType(ListTile)),
        matching: find.byIcon(Icons.delete),
      );
      expect(deleteButton, findsOneWidget);
      await tester.tap(deleteButton);
      await tester.pump();

      expect(deletedItem, isNotNull);
      expect(deletedItem?.name, 'New Car');
    });
  });
}
