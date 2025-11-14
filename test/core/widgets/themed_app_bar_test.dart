import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_calculator/core/themes/app_themes.dart';
import 'package:financial_calculator/core/widgets/themed_app_bar.dart';

void main() {
  Widget createTestableWidget({required Widget child}) {
    return MaterialApp(
      theme: AppThemes.lightTheme,
      home: Scaffold(
        appBar: child as PreferredSizeWidget?,
      ),
    );
  }

  group('ThemedAppBar Widget Tests', () {
    testWidgets('should display the correct title', (WidgetTester tester) async {
      const String testTitle = 'Financial Calculator';
      await tester.pumpWidget(
        createTestableWidget(
          child: const ThemedAppBar(title: testTitle),
        ),
      );

      expect(find.text(testTitle), findsOneWidget);
    });

    testWidgets('should apply the primaryContainer color from the theme', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestableWidget(
          child: const ThemedAppBar(title: 'Theme Test'),
        ),
      );

      final appBar = tester.widget<AppBar>(find.byType(AppBar));

      expect(appBar.backgroundColor, AppThemes.lightTheme.colorScheme.primaryContainer);
    });

    testWidgets('should display and respond to an action button tap', (WidgetTester tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        createTestableWidget(
          child: ThemedAppBar(
            title: 'Action Test',
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  wasPressed = true;
                },
              ),
            ],
          ),
        ),
      );

      final iconButtonFinder = find.byIcon(Icons.settings);

      expect(iconButtonFinder, findsOneWidget);

      await tester.tap(iconButtonFinder);
      await tester.pump();

      expect(wasPressed, isTrue);
    });
  });
}
