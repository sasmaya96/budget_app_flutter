// ============================================================
// FILE: transaction_list_screen.dart
// BERISI: HALAMAN DAFTAR SEMUA TRANSAKSI DENGAN FILTER
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'add_transaction_screen.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  // STATE UNTUK FILTER
  String _search = '';                    // Kata kunci pencarian
  TransactionType? _filterType;          // Filter jenis (income/expense)
  String? _filterCategoryId;             // Filter kategori

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();

    // ========================================================
    // PROSES FILTER DATA
    // ========================================================
    List<Transaction> filtered = provider.transactions.where((t) {
      // Filter jenis
      if (_filterType != null && t.type != _filterType) return false;

      // Filter kategori
      if (_filterCategoryId != null && t.categoryId != _filterCategoryId) {
        return false;
      }

      // Filter pencarian (case insensitive)
      if (_search.isNotEmpty &&
          !t.title.toLowerCase().contains(_search.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Semua Transaksi'),
        actions: [
          // TOMBOL FILTER
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () => _showFilterSheet(context, provider),
          ),
        ],
      ),
      body: Column(
        children: [
          // ==================================================
          // SEARCH BAR
          // ==================================================
          Container(
            color: AppColors.cherry,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Cari transaksi...',
                hintStyle: TextStyle(color: AppColors.grey),
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.grey),
                filled: true,
                fillColor: AppColors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // ==================================================
          // ACTIVE FILTERS CHIPS (MENAMPILKAN FILTER YANG SEDANG AKTIF)
          // ==================================================
          if (_filterType != null || _filterCategoryId != null)
            Container(
              color: AppColors.oat,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text('Filter: ',
                      style: TextStyle(fontSize: 12, color: AppColors.grey)),

                  // CHIP FILTER JENIS
                  if (_filterType != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Chip(
                        label: Text(_filterType == TransactionType.income
                            ? 'Pemasukan'
                            : 'Pengeluaran'),
                        deleteIcon: const Icon(Icons.close, size: 14),
                        onDeleted: () => setState(() => _filterType = null),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),

                  // CHIP FILTER KATEGORI
                  if (_filterCategoryId != null)
                    Chip(
                      label: Text(provider
                          .getCategoryById(_filterCategoryId!)
                          ?.name ??
                          ''),
                      deleteIcon: const Icon(Icons.close, size: 14),
                      onDeleted: () => setState(() => _filterCategoryId = null),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ),

          // ==================================================
          // DAFTAR TRANSAKSI (LISTVIEW)
          // ==================================================
          Expanded(
            child: filtered.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off_rounded, size: 48, color: AppColors.oatDark),
                  const SizedBox(height: 12),
                  const Text('Tidak ada transaksi',
                      style: TextStyle(color: AppColors.grey)),
                ],
              ),
            )
                : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, idx) {
                final t = filtered[idx];
                final cat = provider.getCategoryById(t.categoryId);
                return Card(
                  margin: EdgeInsets.zero,
                  child: TransactionTile(
                    transaction: t,
                    category: cat,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddTransactionScreen(existing: t),
                      ),
                    ),
                    onDelete: () {
                      provider.deleteTransaction(t.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Transaksi dihapus')),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // TOMBOL TAMBAH (FAB)
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  // ==========================================================
  // BOTTOM SHEET UNTUK FILTER
  // ==========================================================
  void _showFilterSheet(BuildContext context, BudgetProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (_, setSheetState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Filter Transaksi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),

              const Text('Jenis',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                children: [
                  // FILTER CHIP: SEMUA
                  FilterChip(
                    label: const Text('Semua'),
                    selected: _filterType == null,
                    onSelected: (_) {
                      setSheetState(() {});
                      setState(() => _filterType = null);
                    },
                    selectedColor: AppColors.butter,
                    checkmarkColor: AppColors.cherry,
                  ),

                  // FILTER CHIP: PEMASUKAN
                  FilterChip(
                    label: const Text('Pemasukan'),
                    selected: _filterType == TransactionType.income,
                    onSelected: (_) {
                      setSheetState(() {});
                      setState(() => _filterType = TransactionType.income);
                    },
                    selectedColor: AppColors.olive,
                    labelStyle: TextStyle(
                        color: _filterType == TransactionType.income
                            ? Colors.white
                            : null),
                    checkmarkColor: Colors.white,
                  ),

                  // FILTER CHIP: PENGELUARAN
                  FilterChip(
                    label: const Text('Pengeluaran'),
                    selected: _filterType == TransactionType.expense,
                    onSelected: (_) {
                      setSheetState(() {});
                      setState(() => _filterType = TransactionType.expense);
                    },
                    selectedColor: AppColors.cherry,
                    labelStyle: TextStyle(
                        color: _filterType == TransactionType.expense
                            ? Colors.white
                            : null),
                    checkmarkColor: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // TOMBOL TERAPKAN
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Terapkan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}