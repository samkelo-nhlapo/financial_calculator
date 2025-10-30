import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_calculator/core/themes/app_themes.dart';
//import 'package:financial_calculator/features/finance/widgets/dialogs/themed_app_bar.dart';
import 'package:financial_calculator/core/widgets/themed_app_bar.dart';

void main() {
  // A helper function to create a testable widget.
  // This wraps the widget in a MaterialApp to provide theme and context,
  // which is necessary for rendering widgets like AppBar.
  Widget createTestableWidget({required Widget child}) {
    return MaterialApp(
      // Use one of your actual themes for realistic testing.
      theme: AppThemes.lightTheme,
      home: Scaffold(
        appBar: child as PreferredSizeWidget?,
      ),
    );
  }

  group('ThemedAppBar Widget Tests', () {
    testWidgets('should display the correct title', (WidgetTester tester) async {
      // ARRANGE: Define the title and build the widget.
      const String testTitle = 'Financial Calculator';
      await tester.pumpWidget(
        createTestableWidget(
          child: const ThemedAppBar(title: testTitle),
        ),
      );

      // ACT & ASSERT: Find the Text widget with the specified title.
      // findsOneWidget confirms it is displayed exactly once.
      expect(find.text(testTitle), findsOneWidget);
    });

    testWidgets('should apply the primaryContainer color from the theme', (WidgetTester tester) async {
      // ARRANGE: Build the widget within our test wrapper.
      await tester.pumpWidget(
        createTestableWidget(
          child: const ThemedAppBar(title: 'Theme Test'),
        ),
      );

      // ACT: Find the AppBar widget itself using its type.
      final appBar = tester.widget<AppBar>(find.byType(AppBar));

      // ASSERT: Check if its background color matches the light theme's colorScheme.primaryContainer.
      expect(appBar.backgroundColor, AppThemes.lightTheme.colorScheme.primaryContainer);
    });

    testWidgets('should display and respond to an action button tap', (WidgetTester tester) async {
      // ARRANGE: Create a boolean flag to track if the button was pressed.
      bool wasPressed = false;

      // Build the AppBar with an IconButton in the actions list.
      await tester.pumpWidget(
        createTestableWidget(
          child: ThemedAppBar(
            title: 'Action Test',
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  // The callback sets the flag to true.
                  wasPressed = true;
                },
              ),
            ],
          ),
        ),
      );

      // ACT: Find the settings icon and tap it.
      final iconButtonFinder = find.byIcon(Icons.settings);

      // First, ensure the button is on screen before trying to tap it.
      expect(iconButtonFinder, findsOneWidget);

      // Simulate a user tap.
      await tester.tap(iconButtonFinder);
      // Rebuild the widget tree after the state change (if any).
      await tester.pump();

      // ASSERT: Verify that the onPressed callback was triggered and our flag is now true.
      expect(wasPressed, isTrue);
    });
  });
}
