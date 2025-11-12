// --- 1. IMPORT THE NEW SERVICE ---
import 'package:financial_calculator/core/services/app_review_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'mock_services.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
      Widget widget, {
        LocalStorageService? localStorageService,
        ThemeService? themeService,
        // --- 2. ADD THE NEW PARAMETER ---
        AppReviewService? appReviewService,
      }) async {
    // --- 3. GET THE MOCK SERVICES ---
    final mockStorage = localStorageService ?? getMockLocalStorageService();
    final mockTheme = themeService ?? getMockThemeService();
    final mockReview = appReviewService ?? getMockAppReviewService(); // <-- Get the review mock

    await pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeService>(create: (_) => mockTheme),
          Provider<LocalStorageService>.value(value: mockStorage),
          // Provide the review service so FinanceModel can access it.
          Provider<AppReviewService>.value(value: mockReview),

          // --- 4. UPDATE THE FINANCEMODEL PROVIDER ---
          // It now needs both services to be created.
          ChangeNotifierProvider<FinanceModel>(
            create: (_) => FinanceModel(
              storageService: mockStorage,
              reviewService: mockReview, // <-- Pass it here
            ),
          ),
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
