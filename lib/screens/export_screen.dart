// ============================================================
// FILE: export_screen.dart
// BERISI: EXPORT PDF PROFESIONAL & FILTER TANGGAL KUSTOM
// ============================================================

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/budget_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  DateTime _startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _endDate = DateTime.now();
  bool _generating = false;

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.cherry,
            onPrimary: AppColors.butter,
            surface: AppColors.white,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  // ==========================================================
  // PEMBUATAN PDF PROFESIONAL (DENGAN TABEL & BOX)
  // ==========================================================
  Future<pw.Document> _buildPdf(BudgetProvider provider) async {
    final transactions = provider.transactionsInRange(_startDate, _endDate);
    final totalInc = transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (s, t) => s + t.amount);
    final totalExp = transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (s, t) => s + t.amount);

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (ctx) => pw.Column(
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'LAPORAN KEUANGAN',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#75070C'),
                      ),
                    ),
                    pw.Text(
                      'BudgetKu Personal Tracker',
                      style: const pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.grey,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      provider.userName,
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(
                      provider.userEmail,
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Divider(thickness: 2, color: PdfColor.fromHex('#75070C')),
            pw.SizedBox(height: 20),
          ],
        ),
        build: (ctx) => [
          pw.Text(
            'Periode Laporan: ${formatDate(_startDate)} - ${formatDate(_endDate)}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 20),

          // RINGKASAN BOX
          pw.Row(
            children: [
              _pdfSummaryBox('Total Pemasukan', totalInc, PdfColors.green700),
              pw.SizedBox(width: 15),
              _pdfSummaryBox('Total Pengeluaran', totalExp, PdfColors.red700),
              pw.SizedBox(width: 15),
              _pdfSummaryBox(
                'Saldo Bersih',
                totalInc - totalExp,
                PdfColors.blue700,
              ),
            ],
          ),
          pw.SizedBox(height: 30),

          // TABEL TRANSAKSI
          pw.Text(
            'DETAIL TRANSAKSI',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: ['Tanggal', 'Kategori', 'Judul', 'Jenis', 'Jumlah'],
            data: transactions
                .map(
                  (t) => [
                    formatDate(t.date),
                    provider.getCategoryById(t.categoryId)?.name ?? '-',
                    t.title,
                    t.type == TransactionType.income
                        ? 'Pemasukan'
                        : 'Pengeluaran',
                    formatCurrency(t.amount),
                  ],
                )
                .toList(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#75070C'),
            ),
            cellHeight: 25,
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.centerLeft,
              3: pw.Alignment.center,
              4: pw.Alignment.centerRight,
            },
          ),
        ],
        footer: (ctx) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 20),
          child: pw.Text(
            'Halaman ${ctx.pageNumber} dari ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
          ),
        ),
      ),
    );

    return pdf;
  }

  pw.Widget _pdfSummaryBox(String label, double value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              formatCurrency(value),
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final transactions = provider.transactionsInRange(_startDate, _endDate);
    final totalExp = transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (s, t) => s + t.amount);

    return Scaffold(
      appBar: AppBar(title: const Text('Export & Laporan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // PROFIL SINGKAT
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.cherry,
                child: Icon(Icons.person, color: Colors.white),
              ),
              title: Text(
                provider.userName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Email: ${provider.userEmail}'),
              trailing: const Icon(
                Icons.verified_user_rounded,
                color: AppColors.olive,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // FILTER TANGGAL
          const Text(
            'Rentang Laporan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _pickDateRange,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.oatDark),
              ),
              child: Row(
                children: [
                  const Icon(Icons.date_range_rounded, color: AppColors.cherry),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tanggal Terpilih',
                          style: TextStyle(color: AppColors.grey, fontSize: 12),
                        ),
                        Text(
                          formatDateRange(_startDate, _endDate),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.edit_calendar_rounded,
                    size: 20,
                    color: AppColors.grey,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // PREVIEW SINGKAT DI LAYAR
          if (transactions.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cherry.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Pengeluaran:',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        formatCurrency(totalExp),
                        style: const TextStyle(
                          color: AppColors.cherry,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Jumlah Transaksi:',
                        style: TextStyle(color: AppColors.grey, fontSize: 13),
                      ),
                      Text(
                        '${transactions.length} Item',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 32),

          // TOMBOL AKSI
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: transactions.isEmpty || _generating
                  ? null
                  : () async {
                      setState(() => _generating = true);
                      try {
                        final pdf = await _buildPdf(provider);
                        setState(() => _generating = false);
                        if (!mounted) return;
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PdfPreviewScreen(
                              pdfDoc: pdf,
                              startDate: _startDate,
                              endDate: _endDate,
                            ),
                          ),
                        );
                      } catch (e) {
                        setState(() => _generating = false);
                        if (mounted)
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text('Gagal: $e')));
                      }
                    },
              icon: _generating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf_rounded),
              label: const Text('Lihat & Kirim Laporan'),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Laporan akan dikirimkan ke: ${provider.userEmail}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}

class PdfPreviewScreen extends StatelessWidget {
  final pw.Document pdfDoc;
  final DateTime startDate;
  final DateTime endDate;

  const PdfPreviewScreen({
    super.key,
    required this.pdfDoc,
    required this.startDate,
    required this.endDate,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.read<BudgetProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pratinjau Laporan')),
      body: PdfPreview(
        build: (format) => pdfDoc.save(),
        allowPrinting: true,
        allowSharing: true,
        pdfFileName:
            'laporan_${formatDate(startDate)}-${formatDate(endDate)}.pdf',
        shareActionExtraSubject:
            'Laporan Keuangan BudgetKu - ${provider.userName}',
        shareActionExtraBody:
            'Halo, berikut adalah laporan keuangan saya periode ${formatDateRange(startDate, endDate)}.',
      ),
    );
  }
}
