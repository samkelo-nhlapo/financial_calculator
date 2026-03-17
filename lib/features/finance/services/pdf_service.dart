// lib/features/finance/services/pdf_service.dart

import 'dart:io';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfService {
  final List<TransactionItem> incomes;
  final List<ExpenseItem> expenses;
  final List<SavingItem> savings;
  final List<DeletedItem> deletedItems;
  final double totalIncome;
  final double totalExpenses;
  final double totalSavings;
  final double disposableIncome;
  final String locale;
  final String? currencyCode;
  final AppLocalizations l10n;

  PdfService({
    required this.incomes,
    required this.expenses,
    required this.savings,
    required this.deletedItems,
    required this.totalIncome,
    required this.totalExpenses,
    required this.totalSavings,
    required this.disposableIncome,
    required this.locale,
    this.currencyCode,
    required this.l10n,
  });

  static Future<_PdfFonts>? _cachedFonts;

  Future<String> generatePdf() async {
    final pdf = pw.Document();

    final currencyFormat = CurrencyHelper.currencyFormat(locale, currencyCode);
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    final fonts = await (_cachedFonts ??= _loadFonts());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(
          base: fonts.regular,
          bold: fonts.bold,
        ),
        build: (context) => [
          _buildHeader(context, boldFont: fonts.bold),
          pw.Divider(thickness: 2),
          pw.SizedBox(height: 20),
          _buildSummarySection(
            context,
            currencyFormat,
            boldFont: fonts.bold,
            font: fonts.regular,
          ),
          pw.SizedBox(height: 20),
          _buildCategorySection(
            context,
            l10n.incomeItems,
            incomes,
            currencyFormat,
            font: fonts.regular,
            boldFont: fonts.bold,
          ),
          _buildCategorySection(
            context,
            l10n.expenseItems,
            expenses,
            currencyFormat,
            font: fonts.regular,
            boldFont: fonts.bold,
          ),
          _buildCategorySection(
            context,
            l10n.savingItems,
            savings,
            currencyFormat,
            font: fonts.regular,
            boldFont: fonts.bold,
          ),
          pw.SizedBox(height: 10),
          pw.Divider(),
          pw.SizedBox(height: 10),
          _buildHistorySection(
            context,
            deletedItems,
            currencyFormat,
            dateFormat,
            font: fonts.regular,
            boldFont: fonts.bold,
          ),
        ],
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/financial_summary.pdf");
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  Future<_PdfFonts> _loadFonts() async {
    final regular = await rootBundle.load('assets/fonts/NotoSans-Regular.ttf');
    final bold = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
    return _PdfFonts(
      regular: pw.Font.ttf(regular),
      bold: pw.Font.ttf(bold),
    );
  }

  pw.Widget _buildHeader(pw.Context context, {required pw.Font boldFont}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          l10n.pdfReportTitle,
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          l10n.pdfGeneratedOn(
            DateFormat('yyyy-MM-dd').format(DateTime.now()),
          ),
          style: const pw.TextStyle(fontSize: 12),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          l10n.pdfCurrencyLabel(
            CurrencyHelper.getCurrencySymbol(locale, currencyCode),
          ),
          style: const pw.TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  pw.Widget _buildSummarySection(
    pw.Context context,
    NumberFormat currencyFormat, {
    required pw.Font boldFont,
    required pw.Font font,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            l10n.financialSummary,
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 12),
          _buildSummaryRow(l10n.totalIncome, totalIncome, currencyFormat,
              isPositive: true),
          _buildSummaryRow(l10n.totalExpenses, totalExpenses, currencyFormat,
              isPositive: false),
          _buildSummaryRow(l10n.totalSavings, totalSavings, currencyFormat,
              isPositive: false),
          pw.Divider(),
          _buildSummaryRow(
            l10n.disposableIncome,
            disposableIncome,
            currencyFormat,
            isPositive: disposableIncome >= 0,
            isTotal: true,
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryRow(
    String label,
    double amount,
    NumberFormat currencyFormat, {
    required bool isPositive,
    bool isTotal = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: isTotal ? 14 : 12,
              fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            currencyFormat.format(amount),
            style: pw.TextStyle(
              fontSize: isTotal ? 14 : 12,
              fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: isTotal
                  ? (isPositive ? PdfColors.green : PdfColors.red)
                  : (isPositive ? PdfColors.green : PdfColors.black),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildCategorySection(
    pw.Context context,
    String title,
    List<FinancialItem> items,
    NumberFormat currencyFormat, {
    required pw.Font font,
    required pw.Font boldFont,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        if (items.isEmpty)
          pw.Text(
            l10n.noItems,
            style: pw.TextStyle(
                font: font, fontSize: 12, fontStyle: pw.FontStyle.italic),
          )
        else
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(3),
              1: const pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(
                      l10n.name,
                      style: pw.TextStyle(
                          font: boldFont, fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(
                      l10n.amount,
                      style: pw.TextStyle(
                          font: boldFont, fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                ],
              ),
              for (final item in items)
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        _getItemName(item),
                        style: pw.TextStyle(font: font, fontSize: 10),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        _getItemAmount(item, currencyFormat),
                        style: pw.TextStyle(font: font, fontSize: 10),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        pw.SizedBox(height: 16),
      ],
    );
  }

  String _getItemName(FinancialItem item) {
    if (item is TransactionItem) {
      return item.name;
    } else if (item is ExpenseItem) {
      return item.isPayoff
          ? '${item.name} (${l10n.payoffLabel})'
          : item.name;
    } else if (item is SavingItem) {
      final typeLabel = item.type == SavingType.goalBased
          ? l10n.goalBased
          : l10n.general;
      return '${item.name} ($typeLabel)';
    }
    return item.name;
  }

  String _categoryLabel(Category category) {
    switch (category) {
      case Category.income:
        return l10n.income;
      case Category.expense:
        return l10n.expenses;
      case Category.saving:
        return l10n.savings;
    }
  }

  String _getItemAmount(FinancialItem item, NumberFormat currencyFormat) {
    if (item is TransactionItem) {
      return currencyFormat.format(item.amount);
    } else if (item is ExpenseItem) {
      return currencyFormat.format(item.monthlyEquivalent);
    } else if (item is SavingItem) {
      return currencyFormat.format(item.monthlyContribution);
    }
    return currencyFormat.format(item.amount);
  }

  pw.Widget _buildHistorySection(
    pw.Context context,
    List<DeletedItem> deletedItems,
    NumberFormat currencyFormat,
    DateFormat dateFormat, {
    required pw.Font font,
    required pw.Font boldFont,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          l10n.recentlyDeletedItems,
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        if (deletedItems.isEmpty)
          pw.Text(
            l10n.noDeletedItems,
            style: pw.TextStyle(
                font: font, fontSize: 12, fontStyle: pw.FontStyle.italic),
          )
        else
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(2), // Name
              1: const pw.FlexColumnWidth(1), // Category
              2: const pw.FlexColumnWidth(2), // Amount
              3: const pw.FlexColumnWidth(2), // Date Deleted
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(l10n.name,
                        style: pw.TextStyle(
                            font: boldFont, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(l10n.categoryLabel,
                        style: pw.TextStyle(
                            font: boldFont, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(l10n.amount,
                        style: pw.TextStyle(
                            font: boldFont, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(l10n.deletedOn,
                        style: pw.TextStyle(
                            font: boldFont, fontWeight: pw.FontWeight.bold)),
                  ),
                ],
              ),
              for (final deletedItem in deletedItems.take(10))
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        deletedItem.item.name,
                        style: pw.TextStyle(font: font, fontSize: 10),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        _categoryLabel(deletedItem.category),
                        style: pw.TextStyle(font: font, fontSize: 10),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        _getItemAmount(deletedItem.item, currencyFormat),
                        style: pw.TextStyle(font: font, fontSize: 10),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        dateFormat.format(deletedItem.deletedAt),
                        style: pw.TextStyle(font: font, fontSize: 10),
                      ),
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

class _PdfFonts {
  final pw.Font regular;
  final pw.Font bold;

  const _PdfFonts({
    required this.regular,
    required this.bold,
  });
}
