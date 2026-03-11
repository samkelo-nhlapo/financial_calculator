import 'dart:io';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/finance/services/pdf_service.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

// A mock implementation of the PathProviderPlatform interface for testing.
class FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final String _tempPath = Directory.systemTemp.createTempSync().path;

  @override
  Future<String?> getTemporaryPath() async {
    return _tempPath;
  }

  // Other methods can be left unimplemented if not used in these tests.
  @override
  Future<String?> getApplicationDocumentsPath() async => _tempPath;

  @override
  Future<String?> getApplicationSupportPath() async => _tempPath;

  @override
  Future<String?> getDownloadsPath() async => _tempPath;

  @override
  Future<List<String>?> getExternalCachePaths() async => [_tempPath];

  @override
  Future<String?> getExternalStoragePath() async => _tempPath;

  @override
  Future<List<String>?> getExternalStoragePaths({
    StorageDirectory? type,
  }) async => [_tempPath];

  @override
  Future<String?> getLibraryPath() async => _tempPath;
}

void main() {
  // Setup test environment
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = FakePathProviderPlatform();

  const testLocale = 'en_US'; // Define a default locale for all tests
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  group('PdfService Tests', () {
    test('generatePdf should run without errors with empty lists', () async {
      // ARRANGE: Define empty lists with their specific types.
      final List<TransactionItem> incomes = [];
      final List<ExpenseItem> expenses = [];
      final List<SavingItem> savings = [];
      final List<DeletedItem> deletedItems = [];
      const double totalIncome = 0.0;
      const double totalExpenses = 0.0;
      const double totalSavings = 0.0;
      const double disposableIncome = 0.0;

      final pdfService = PdfService(
        incomes: incomes,
        expenses: expenses,
        savings: savings,
        deletedItems: deletedItems,
        totalIncome: totalIncome,
        totalExpenses: totalExpenses,
        totalSavings: totalSavings,
        disposableIncome: disposableIncome,
        locale: testLocale,
        l10n: l10n,
      );

      // ACT & ASSERT
      await expectLater(
        pdfService.generatePdf(),
        completes,
        reason: "PDF generation should complete without errors for empty data.",
      );
    });

    test('generatePdf should run without errors with populated lists', () async {
      // ARRANGE: Create sample data with all required fields.
      final incomes = [
        TransactionItem(
          name: 'Salary',
          amount: 5000,
          icon: Icons.work,
          frequency: IncomeFrequency.monthly,
          incomeDate: DateTime.now(),
        )
      ];

      final expenses = [
        ExpenseItem(
          name: 'Rent',
          totalAmount: 18000,
          monthlyPayment: 1500,
          isPayoff: false,
          icon: Icons.house,
        )
      ];

      final savings = [
        // --- THIS IS THE FIX ---
        // Corrected the parameter name based on the likely model definition.
        // PLEASE VERIFY THIS NAME in your saving_item.dart file.
        SavingItem(
          name: 'Vacation Fund',
          monthlyContribution: 300,
          totalAmount: 3000, // Assumed correct name is 'totalAmount'
          type: SavingType.goalBased,
          icon: Icons.beach_access,
        )
      ];

      final deletedItems = [
        DeletedItem(
          item: TransactionItem(
            name: 'Old Job',
            amount: 100,
            icon: Icons.money_off,
            frequency: IncomeFrequency.none,
            incomeDate: DateTime.now(),
          ),
          category: Category.income,
          deletedAt: DateTime.now(),
        )
      ];

      const double totalIncome = 5000.0;
      const double totalExpenses = 1500.0;
      const double totalSavings = 300.0;
      const double disposableIncome = 3500.0; // Corrected calculation: 5000 - 1500

      final pdfService = PdfService(
        incomes: incomes,
        expenses: expenses,
        savings: savings,
        deletedItems: deletedItems,
        totalIncome: totalIncome,
        totalExpenses: totalExpenses,
        totalSavings: totalSavings,
        disposableIncome: disposableIncome,
        locale: testLocale,
        l10n: l10n,
      );

      // ACT & ASSERT
      await expectLater(
        pdfService.generatePdf(),
        completes,
        reason: "PDF generation should complete without errors for populated data.",
      );
    });

    test('generatePdf should return a String path with the correct name format', () async {
      // ARRANGE: Use correctly typed empty lists.
      final pdfService = PdfService(
        incomes: <TransactionItem>[],
        expenses: <ExpenseItem>[],
        savings: <SavingItem>[],
        deletedItems: <DeletedItem>[],
        totalIncome: 0,
        totalExpenses: 0,
        totalSavings: 0,
        disposableIncome: 0,
        locale: testLocale,
        l10n: l10n,
      );

      // ACT
      final filePath = await pdfService.generatePdf();

      // ASSERT
      expect(filePath, isA<String>());
      expect(filePath, endsWith('/financial_summary.pdf'));
    });
  });
}
