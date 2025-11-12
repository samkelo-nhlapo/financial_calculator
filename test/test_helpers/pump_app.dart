import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

// Import the new FinanceModel class we just created.
import 'package:financial_calculator/features/finance/models/financial_model.dart';

import 'mock_services.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
      Widget widget, {
        LocalStorageService? localStorageService,
        ThemeService? themeService,
      }) async {
    final mockStorage = localStorageService ?? getMockLocalStorageService();
    final mockTheme = themeService ?? getMockThemeService();

    await pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeService>(create: (_) => mockTheme),
          Provider<LocalStorageService>.value(value: mockStorage),

          // --- THIS IS THE FIX ---
          // Provide the actual FinanceModel, which the ExpenseScreen will
          // listen to for its data (incomes, expenses, etc.).
          ChangeNotifierProvider<FinanceModel>(
            create: (_) => FinanceModel(storageService: mockStorage),
          ),
          // --------------------
        ],
        child: Builder(
          builder: (context) {
            final themeMode = Provider.of<ThemeService>(context).themeMode;

            return MaterialApp(
              theme: ThemeData.light(),
              darkTheme: ThemeData.dark(),
              themeMode: themeMode,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('en', ''),
              ],
              home: Scaffold(
                body: widget,
              ),
            );
          },
        ),
      ),
    );
  }
}
