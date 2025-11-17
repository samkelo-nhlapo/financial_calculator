// lib/features/finance/services/pdf_service.dart

import 'dart:io';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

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
  });

  Future<String> generatePdf() async {
    final pdf = pw.Document();

    final currencyFormat = NumberFormat.simpleCurrency(locale: locale);
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    final font = await PdfGoogleFonts.openSansRegular();
    final boldFont = await PdfGoogleFonts.openSansBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          _buildHeader(context, boldFont: boldFont),
          pw.Divider(thickness: 2),
          pw.SizedBox(height: 20),
          _buildSummarySection(context, currencyFormat, boldFont: boldFont, font: font),
          pw.SizedBox(height: 20),
          _buildCategorySection(context, 'Income Items', incomes, currencyFormat, font: font, boldFont: boldFont),
          _buildCategorySection(context, 'Expense Items', expenses, currencyFormat, font: font, boldFont: boldFont),
          _buildCategorySection(context, 'Saving Items', savings, currencyFormat, font: font, boldFont: boldFont),
          pw.SizedBox(height: 10),
          pw.Divider(),
          pw.SizedBox(height: 10),
          _buildHistorySection(context, deletedItems, currencyFormat, dateFormat, font: font, boldFont: boldFont),
        ],
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/financial_summary.pdf");
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  pw.Widget _buildHeader(pw.Context context, {required pw.Font boldFont}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Financial Summary Report',
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          'Generated on ${DateFormat('yyyy-MM-dd').format(DateTime.now())}',
          style: const pw.TextStyle(fontSize: 12),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Currency: ${NumberFormat.simpleCurrency(locale: locale).currencySymbol}',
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
            'Financial Summary',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 12),
          _buildSummaryRow('Total Income', totalIncome, currencyFormat, isPositive: true),
          _buildSummaryRow('Total Expenses', totalExpenses, currencyFormat, isPositive: false),
          _buildSummaryRow('Total Savings', totalSavings, currencyFormat, isPositive: false),
          pw.Divider(),
          _buildSummaryRow(
            'Disposable Income',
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
            'No items',
            style: pw.TextStyle(font: font, fontSize: 12, fontStyle: pw.FontStyle.italic),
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
                      'Name',
                      style: pw.TextStyle(font: boldFont, fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(
                      'Amount',
                      style: pw.TextStyle(font: boldFont, fontWeight: pw.FontWeight.bold),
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
      return '${item.name}${item.isPayoff ? ' (Payoff)' : ''}';
    } else if (item is SavingItem) {
      return '${item.name} (${item.type == SavingType.goalBased ? 'Goal-Based' : 'General'})';
    }
    return item.name;
  }

  String _getItemAmount(FinancialItem item, NumberFormat currencyFormat) {
    if (item is TransactionItem) {
      return currencyFormat.format(item.amount);
    } else if (item is ExpenseItem) {
      return currencyFormat.format(item.monthlyPayment);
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
          'Recently Deleted Items',
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        if (deletedItems.isEmpty)
          pw.Text(
            'No deleted items',
            style: pw.TextStyle(font: font, fontSize: 12, fontStyle: pw.FontStyle.italic),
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
                    child: pw.Text('Name', style: pw.TextStyle(font: boldFont, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Category', style: pw.TextStyle(font: boldFont, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Amount', style: pw.TextStyle(font: boldFont, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Date Deleted', style: pw.TextStyle(font: boldFont, fontWeight: pw.FontWeight.bold)),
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
                        deletedItem.category.name,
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
