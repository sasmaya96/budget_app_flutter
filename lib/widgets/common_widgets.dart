// ============================================================
// FILE: common_widgets.dart
// BERISI: WIDGET REUSABLE YANG BISA DIPAKAI DI BANYAK SCREEN
// ============================================================

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../models/models.dart';

// ============================================================
// SECTION HEADER - HEADER DENGAN JUDUL DAN TOMBOL AKSI
// Contoh: "Transaksi Terakhir" + tombol "Lihat Semua"
// ============================================================
class SectionHeader extends StatelessWidget {
  final String title;           // Judul (contoh: "Transaksi Terakhir")
  final String? actionLabel;    // Teks tombol (contoh: "Lihat Semua")
  final VoidCallback? onAction; // Fungsi saat tombol diklik

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // JUDUL
        Text(title, style: Theme.of(context).textTheme.titleLarge),

        // TOMBOL AKSI (jika ada)
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.cherry,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(actionLabel!,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }
}

// ============================================================
// SUMMARY CARD - CARD UNTUK MENAMPILKAN RINGKASAN
// Contoh: Pemasukan bulan ini, Pengeluaran bulan ini
// ============================================================
class SummaryCard extends StatelessWidget {
  final String label;     // Label (contoh: "Pemasukan Bulan Ini")
  final double amount;    // Jumlah uang
  final bool isIncome;    // Apakah ini pemasukan?
  final bool isBalance;   // Apakah ini total saldo?

  const SummaryCard({
    super.key,
    required this.label,
    required this.amount,
    this.isIncome = false,
    this.isBalance = false,
  });

  @override
  Widget build(BuildContext context) {
    // TENTUKAN WARNA & IKON BERDASARKAN JENIS CARD
    Color bgColor;
    Color textColor;
    Color labelColor;
    IconData icon;

    if (isBalance) {
      // CARD SALDO TOTAL
      bgColor = AppColors.cherry;
      textColor = AppColors.butter;
      labelColor = AppColors.butter.withOpacity(0.8);
      icon = Icons.account_balance_wallet_rounded;
    } else if (isIncome) {
      // CARD PEMASUKAN
      bgColor = AppColors.olive;
      textColor = AppColors.butter;
      labelColor = AppColors.butter.withOpacity(0.8);
      icon = Icons.arrow_downward_rounded;
    } else {
      // CARD PENGELUARAN
      bgColor = AppColors.white;
      textColor = AppColors.cherry;
      labelColor = AppColors.grey;
      icon = Icons.arrow_upward_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: bgColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LABEL + IKON
          Row(
            children: [
              Icon(icon, color: labelColor, size: 16),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                      color: labelColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          // JUMLAH UANG
          Text(
            formatCurrency(amount),
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// TRANSACTION TILE - ITEM TRANSAKSI UNTUK LIST
// ============================================================
class TransactionTile extends StatelessWidget {
  final Transaction transaction;  // Data transaksi
  final Category? category;       // Data kategori (bisa null)
  final VoidCallback? onTap;      // Fungsi saat diklik (edit)
  final VoidCallback? onDelete;   // Fungsi saat hapus

  const TransactionTile({
    super.key,
    required this.transaction,
    this.category,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final cat = category;

    return InkWell(
      onTap: onTap,  // Klik untuk edit
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // IKON KATEGORI (lingkaran dengan background)
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (cat?.color ?? AppColors.grey).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                cat?.icon ?? Icons.receipt_rounded,
                color: cat?.color ?? AppColors.grey,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            // JUDUL + KATEGORI + TANGGAL
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${cat?.name ?? ''} • ${formatDate(transaction.date)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // JUMLAH (+/-) + TOMBOL HAPUS
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isIncome ? '+' : '-'} ${formatCurrency(transaction.amount)}',
                  style: TextStyle(
                    color: isIncome ? AppColors.olive : AppColors.cherry,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                if (onDelete != null)
                  GestureDetector(
                    onTap: onDelete,
                    child: const Icon(Icons.close, size: 14, color: AppColors.grey),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// BUDGET PROGRESS CARD - CARD UNTUK MENAMPILKAN PROGRESS BUDGET
// ============================================================
class BudgetProgressCard extends StatelessWidget {
  final Category category;   // Kategori yang di-budget
  final double spent;        // Jumlah yang sudah terpakai
  final double limit;        // Batas budget

  const BudgetProgressCard({
    super.key,
    required this.category,
    required this.spent,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    // HITUNG PROGRESS (0.0 - 1.0)
    final progress = (limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0);
    final isOver = spent > limit;  // Apakah melebihi budget?

    // TENTUKAN WARNA PROGRESS BAR
    final progressColor =
    isOver ? AppColors.cherry : (progress > 0.7 ? AppColors.butterDark : AppColors.olive);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: isOver
            ? Border.all(color: AppColors.cherry.withOpacity(0.3), width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // BARIS ATAS: IKON + NAMA + TERPAKAI/LIMIT + LABEL MELEBIHI
          Row(
            children: [
              // IKON KATEGORI
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: category.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(category.icon, color: category.color, size: 18),
              ),
              const SizedBox(width: 10),

              // NAMA KATEGORI + JUMLAH TERPAKAI
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.name,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    Text(
                      '${formatCurrency(spent)} / ${formatCurrency(limit)}',
                      style: const TextStyle(fontSize: 11, color: AppColors.grey),
                    ),
                  ],
                ),
              ),

              // LABEL "MELEBIHI!" JIKA OVER BUDGET
              if (isOver)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.cherry.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Melebihi!',
                    style: TextStyle(
                        color: AppColors.cherry,
                        fontSize: 10,
                        fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          // PROGRESS BAR
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.oat,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 4),

          // PERSENTASE TERPAKAI
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${(progress * 100).toStringAsFixed(0)}% terpakai',
              style: TextStyle(
                  fontSize: 10,
                  color: progressColor,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}