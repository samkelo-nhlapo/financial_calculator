import 'dart:io';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/financial_item.dart';
//import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart'; // ADD THIS IMPORT

class PdfService {
  final List<FinancialItem> incomes;
  final List<FinancialItem> expenses;
  final List<FinancialItem> savings;
  final List<DeletedItem> deletedItems;
  final double totalIncome;
  final double totalExpenses;
  final double totalSavings;
  final double disposableIncome;

  PdfService({
    required this.incomes,
    required this.expenses,
    required this.savings,
    required this.deletedItems,
    required this.totalIncome,
    required this.totalExpenses,
    required this.totalSavings,
    required this.disposableIncome,
  });

  Future<String> generatePdf() async {
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.simpleCurrency(locale: 'en_US');
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    // Load a font that supports currency symbols like '$'
    // This will now work correctly because of the new import.
    final font = await PdfGoogleFonts.openSansRegular();
    final boldFont = await PdfGoogleFonts.openSansBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          _buildHeader(context, font: boldFont),
          pw.Divider(thickness: 2),
          pw.SizedBox(height: 20),

          // --- Calculation Summary ---
          _buildSummarySection(context, currencyFormat, boldFont: boldFont, font: font),
          pw.SizedBox(height: 20),

          // --- Item Details ---
          _buildCategorySection(context, 'Income Items', incomes, currencyFormat, font: font, boldFont: boldFont),
          _buildCategorySection(context, 'Expense Items', expenses, currencyFormat, font: font, boldFont: boldFont),
          _buildCategorySection(context, 'Saving Items', savings, currencyFormat, font: font, boldFont: boldFont),
          pw.SizedBox(height: 10),
          pw.Divider(),
          pw.SizedBox(height: 10),

          // --- Deletion History ---
          _buildHistorySection(context, deletedItems, currencyFormat, dateFormat, font: font, boldFont: boldFont),
        ],
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/financial_summary.pdf");
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  pw.Widget _buildHeader(pw.Context context, {required pw.Font font}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Financial Summary Report', style: pw.TextStyle(font: font, fontSize: 24)),
        pw.SizedBox(height: 5),
        pw.Text('Generated on: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}', style: pw.TextStyle(font: font, fontSize: 12)),
      ],
    );
  }

  pw.Widget _buildSummarySection(pw.Context context, NumberFormat format, {required pw.Font font, required pw.Font boldFont}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Final Calculation', style: pw.TextStyle(font: boldFont, fontSize: 18)),
        pw.SizedBox(height: 10),
        _summaryRow('Total Income', totalIncome, PdfColors.green, format, font, boldFont),
        _summaryRow('Total Expenses', -totalExpenses, PdfColors.red, format, font, boldFont),
        _summaryRow('Total Savings', -totalSavings, PdfColors.orange, format, font, boldFont),
        pw.Divider(height: 10, thickness: 1),
        _summaryRow('Disposable Income', disposableIncome, disposableIncome >= 0 ? PdfColors.blue : PdfColors.red, format, font, boldFont, isTotal: true),
      ],
    );
  }

  pw.Widget _summaryRow(String title, double value, PdfColor color, NumberFormat format, pw.Font font, pw.Font boldFont, {bool isTotal = false}) {
    final style = pw.TextStyle(font: isTotal ? boldFont : font, fontSize: isTotal ? 14 : 12);
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(title, style: style),
          pw.Text(format.format(value), style: style.copyWith(color: color)),
        ],
      ),
    );
  }

  pw.Widget _buildCategorySection(pw.Context context, String title, List<FinancialItem> items, NumberFormat format, {required pw.Font font, required pw.Font boldFont}) {
    if (items.isEmpty) return pw.Container();
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 15),
        pw.Text(title, style: pw.TextStyle(font: boldFont, fontSize: 16)),
        pw.Divider(thickness: 1),
        ...items.map((item) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(item.name, style: pw.TextStyle(font: font)),
            pw.Text(format.format(item.amount), style: pw.TextStyle(font: font)),
          ],
        )),
      ],
    );
  }

  pw.Widget _buildHistorySection(pw.Context context, List<DeletedItem> items, NumberFormat format, DateFormat dateFormat, {required pw.Font font, required pw.Font boldFont}) {
    if (items.isEmpty) return pw.Container();
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 15),
        pw.Text('Deletion History', style: pw.TextStyle(font: boldFont, fontSize: 16)),
        pw.Divider(thickness: 1),
        ...items.map((deleted) {
          final item = deleted.item as FinancialItem;
          return pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 4),
            child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(item.name, style: pw.TextStyle(font: boldFont)),
                        pw.Text(format.format(item.amount), style: pw.TextStyle(font: boldFont, color: PdfColors.red)),
                      ]
                  ),
                  pw.Text(
                    'Added: ${dateFormat.format(deleted.createdAt)} | Deleted: ${dateFormat.format(deleted.deletedAt)}',
                    style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey600),
                  )
                ]
            ),
          );
        }),
      ],
    );
  }
}
