// ============================================================
// FILE: formatters.dart
// BERISI: FUNGSI UNTUK FORMAT CURRENCY, TANGGAL, DLL
// ============================================================

import 'package:intl/intl.dart';

// FORMATTER UNTUK MATA UANG (RUPIAH)
final _currencyFormatter = NumberFormat.currency(
  locale: 'id_ID',      // Lokal Indonesia
  symbol: 'Rp ',        // Simbol Rupiah
  decimalDigits: 0,     // Tanpa desimal (karena Rupiah tidak pakai koma)
);

// FORMATTER UNTUK TANGGAL (contoh: 15 Desember 2024)
final _dateFormatter = DateFormat('dd MMM yyyy', 'id_ID');

// FORMATTER UNTUK BULAN (contoh: Desember 2024)
final _monthFormatter = DateFormat('MMMM yyyy', 'id_ID');

// FORMATTER UNTUK BULAN PENDEK (contoh: Des)
final _shortMonthFormatter = DateFormat('MMM', 'id_ID');

// ============================================================
// FUNGSI FORMAT CURRENCY
// Contoh: formatCurrency(1500000) → "Rp 1.500.000"
// ============================================================
String formatCurrency(double amount) => _currencyFormatter.format(amount);

// ============================================================
// FUNGSI FORMAT TANGGAL
// Contoh: formatDate(DateTime.now()) → "15 Desember 2024"
// ============================================================
String formatDate(DateTime date) => _dateFormatter.format(date);

// ============================================================
// FUNGSI FORMAT BULAN
// Contoh: formatMonth(DateTime.now()) → "Desember 2024"
// ============================================================
String formatMonth(DateTime date) => _monthFormatter.format(date);

// ============================================================
// FUNGSI FORMAT BULAN PENDEK
// Contoh: formatShortMonth(DateTime.now()) → "Des"
// ============================================================
String formatShortMonth(DateTime date) => _shortMonthFormatter.format(date);

// ============================================================
// FUNGSI FORMAT RENTANG TANGGAL
// Contoh: formatDateRange(start, end) → "1 Des 2024 – 15 Des 2024"
// ============================================================
String formatDateRange(DateTime start, DateTime end) {
  return '${_dateFormatter.format(start)} – ${_dateFormatter.format(end)}';
}