import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
// This import is needed because PdfService expects lists of FinancialItem
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/services/pdf_service.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

// A mock implementation of the PathProviderPlatform interface for testing.
class FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final String _tempPath = Directory.systemTemp.createTempSync().path;

  // The 'pdf_service' uses getTemporaryDirectory(), so we must mock getTemporaryPath()
  @override
  Future<String?> getTemporaryPath() async {
    return _tempPath;
  }

  // Also mock the other methods for robustness
  @override
  Future<String?> getApplicationDocumentsPath() async => _tempPath;
  @override
  Future<String?> getApplicationSupportPath() async => _tempPath;
  @override
  Future<String?> getDownloadsPath() async => _tempPath;
  @override
  Future<String?> getExternalStoragePath() async => _tempPath;
  @override
  Future<List<String>?> getExternalCachePaths() async => [_tempPath];
  @override
  Future<List<String>?> getExternalStoragePaths({StorageDirectory? type}) async =>
      [_tempPath];
  @override
  Future<String?> getLibraryPath() async => _tempPath;
}

void main() {
  // This needs to be run only once to set up the mock environment.
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = FakePathProviderPlatform();

  group('PdfService Tests', () {
    test('generatePdf should run without errors with empty lists', () async {
      // ARRANGE: Define empty lists and zero values.
      final List<FinancialItem> incomes = [];
      final List<FinancialItem> expenses = [];
      final List<FinancialItem> savings = [];
      final List<DeletedItem> deletedItems = [];
      const double totalIncome = 0.0;
      const double totalExpenses = 0.0;
      const double totalSavings = 0.0;
      const double disposableIncome = 0.0;

      // Create the PdfService, passing ALL data to the constructor.
      final pdfService = PdfService(
        incomes: incomes,
        expenses: expenses,
        savings: savings,
        deletedItems: deletedItems,
        totalIncome: totalIncome,
        totalExpenses: totalExpenses,
        totalSavings: totalSavings,
        disposableIncome: disposableIncome,
      );

      // ACT & ASSERT: Call generatePdf with no parameters and expect it to complete.
      await expectLater(
        pdfService.generatePdf(),
        completes,
        reason: "PDF generation should complete without errors for empty data.",
      );
    });

    test('generatePdf should run without errors with populated lists', () async {
      // ARRANGE: Create sample data.
      // FIX: Removed the 'createdAt' parameter from all constructors.
      final incomes = [
        TransactionItem(name: 'Salary', amount: 5000, icon: Icons.work)
      ];
      final expenses = [
        ExpenseItem(
            name: 'Rent',
            totalAmount: 18000,
            monthlyPayment: 1500,
            isPayoff: false,
            icon: Icons.house)
      ];
      final savings = [
        SavingItem(
            name: 'Vacation Fund',
            monthlyContribution: 300,
            type: SavingType.goalBased,
            icon: Icons.beach_access)
      ];
      final List<DeletedItem> deletedItems = [];
      const double totalIncome = 5000.0;
      const double totalExpenses = 1500.0;
      const double totalSavings = 300.0;
      const double disposableIncome = 3200.0;

      // Create the PdfService here, passing ALL data.
      final pdfService = PdfService(
        // The service expects List<FinancialItem>, so we cast our specific lists.
        incomes: incomes.cast<FinancialItem>(),
        expenses: expenses.cast<FinancialItem>(),
        savings: savings.cast<FinancialItem>(),
        deletedItems: deletedItems,
        totalIncome: totalIncome,
        totalExpenses: totalExpenses,
        totalSavings: totalSavings,
        disposableIncome: disposableIncome,
      );

      // ACT & ASSERT
      await expectLater(
        pdfService.generatePdf(),
        completes,
        reason: "PDF generation should complete without errors for populated data.",
      );
    });

    test('generatePdf should return a String path with the correct name format',
            () async {
          // ARRANGE: Create the service with empty/zero values.
          final pdfService = PdfService(
            incomes: [],
            expenses: [],
            savings: [],
            deletedItems: [],
            totalIncome: 0,
            totalExpenses: 0,
            totalSavings: 0,
            disposableIncome: 0,
          );

          // ACT: Call generatePdf and store the returned path.
          final filePath = await pdfService.generatePdf();

          // ASSERT:
          // 1. Check that the returned object is a String.
          expect(filePath, isA<String>(), reason: "The method should return a String path.");
          // 2. Check that the file name matches the expected format.
          expect(filePath, endsWith('/financial_summary.pdf'), reason: "File name should be correct.");
        });
  });
}
