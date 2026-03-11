import 'package:financial_calculator/features/finance/widgets/result_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  Widget createTestableWidget(Widget child, {String locale = 'en'}) {
    return MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('de', 'DE'),
      ],
      locale: Locale(locale),
      home: Scaffold(body: Center(child: child)),
    );
  }

  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  group('ResultCard (FinancialSummaryCard) Widget Tests', () {
    testWidgets('should display title, positive amount, and use green gradient',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestableWidget(
        ResultCard(amount: 1550.75, isPositive: true, onTap: () {}),
      ));

      final container = tester
          .widget<Container>(find.byKey(const Key('result_card_container')));
      final decoration = container.decoration as BoxDecoration;
      final gradient = decoration.gradient as LinearGradient;

      expect(find.text(l10n.disposableIncome), findsOneWidget);
      expect(find.textContaining('1,550.75'), findsOneWidget);
      expect(gradient.colors.first, const Color(0x5922C55E));
    });

    testWidgets('should display title, negative amount, and use red gradient',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestableWidget(
        ResultCard(amount: -250.00, isPositive: false, onTap: () {}),
      ));

      final container = tester
          .widget<Container>(find.byKey(const Key('result_card_container')));
      final decoration = container.decoration as BoxDecoration;
      final gradient = decoration.gradient as LinearGradient;

      final amountTextWidget =
          tester.widget<Text>(find.byKey(const Key('result_card_amount')));

      expect(find.text(l10n.disposableIncome), findsOneWidget);

      expect(amountTextWidget.data, contains('250.00'));
      expect(amountTextWidget.data, contains(RegExp(r'[-()]')));

      expect(gradient.colors.first, const Color(0x59EF4444));
    });

    testWidgets('should display zero amount, and use green gradient',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestableWidget(
        ResultCard(amount: 0.0, isPositive: true, onTap: () {}),
      ));

      final container = tester
          .widget<Container>(find.byKey(const Key('result_card_container')));
      final decoration = container.decoration as BoxDecoration;
      final gradient = decoration.gradient as LinearGradient;

      expect(find.text(l10n.disposableIncome), findsOneWidget);
      expect(find.textContaining('0.00'), findsOneWidget);
      expect(gradient.colors.first, const Color(0x5922C55E));
    });

    testWidgets('should call onTap callback when the card is tapped',
        (WidgetTester tester) async {
      bool wasTapped = false;
      await tester.pumpWidget(createTestableWidget(
        ResultCard(
          amount: 100.0,
          isPositive: true,
          onTap: () => wasTapped = true,
        ),
      ));

      await tester.tap(find.byType(ResultCard));
      await tester.pump();

      expect(wasTapped, isTrue,
          reason: 'onTap callback should be triggered when the card is tapped');
    });

    testWidgets('respects locale for currency formatting',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestableWidget(
        ResultCard(
            amount: 1234.56, isPositive: true, onTap: () {}, locale: 'de_DE'),
      ));

      expect(find.textContaining('1.234,56'), findsOneWidget);
    });

    testWidgets('respects an explicit currency code override',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestableWidget(
        ResultCard(
          amount: 1234.56,
          isPositive: true,
          onTap: () {},
          locale: 'en_US',
          currencyCode: 'EUR',
        ),
      ));

      final amountTextWidget = tester.widget<Text>(
        find.byKey(const Key('result_card_amount')),
      );

      expect(
        amountTextWidget.data,
        anyOf(contains('EUR'), contains('€')),
      );
    });
  });
}
