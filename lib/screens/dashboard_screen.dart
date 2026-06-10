// ============================================================
// FILE: dashboard_screen.dart
// BERISI: DASHBOARD DENGAN SAPAAN NAMA USER & BADGE NOTIFIKASI
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../models/models.dart';
import 'add_transaction_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final alerts = provider.alertCount;

    return Scaffold(
      backgroundColor: AppColors.oat,
      body: CustomScrollView(
        slivers: [
          // APP BAR DENGAN ICON ALARM & BADGE
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.cherry,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeader(context, provider),
            ),
            title: const Text('BudgetKu'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: IconButton(
                  icon: Badge(
                    label: alerts > 0 ? Text(alerts.toString()) : null,
                    isLabelVisible: alerts > 0,
                    backgroundColor: AppColors.butter,
                    textColor: AppColors.cherry,
                    child: const Icon(Icons.notifications_none_rounded, size: 28),
                  ),
                  onPressed: () => _showBudgetNotifications(context, provider),
                  tooltip: 'Notifikasi Budget',
                ),
              ),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // RINGKASAN SALDO
                Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        label: 'Pemasukan',
                        amount: provider.thisMonthIncome,
                        isIncome: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        label: 'Pengeluaran',
                        amount: provider.thisMonthExpense,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // SECTION: TRANSAKSI TERAKHIR
                SectionHeader(
                  title: 'Transaksi Terakhir',
                  actionLabel: 'Lihat Semua',
                  onAction: () => context.read<BudgetProvider>().setTab(1),
                ),
                const SizedBox(height: 12),

                if (provider.recentTransactions.isEmpty)
                  _emptyState()
                else
                  Card(
                    child: Column(
                      children: [
                        ...provider.recentTransactions.map((t) {
                          final cat = provider.getCategoryById(t.categoryId);
                          return Column(
                            children: [
                              TransactionTile(
                                transaction: t,
                                category: cat,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddTransactionScreen(
                                        existing: t),
                                  ),
                                ),
                              ),
                              if (t != provider.recentTransactions.last)
                                const Divider(height: 1, indent: 72, endIndent: 16),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, BudgetProvider provider) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.cherry, AppColors.cherryDark],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 100, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'Halo, ${provider.userName}!', 
            style: const TextStyle(
              color: AppColors.butter,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          const Text(
            'Total Saldo Kamu',
            style: TextStyle(
              color: AppColors.butter,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatCurrency(provider.totalBalance),
            style: const TextStyle(
              color: AppColors.butter,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.receipt_long_rounded, 
            size: 56, 
            color: AppColors.oatDark.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          const Text(
            'Belum ada transaksi',
            style: TextStyle(
              color: AppColors.grey, 
              fontSize: 15, 
              fontWeight: FontWeight.bold
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tekan + untuk menambahkan catatan pertama.',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _showBudgetNotifications(BuildContext context, BudgetProvider provider) {
    final expCats = provider.expenseCategories;
    final overBudget = <Map<String, dynamic>>[];
    final nearBudget = <Map<String, dynamic>>[];

    for (final cat in expCats) {
      final budget = provider.getBudgetForCategory(cat.id);
      if (budget == null) continue;
      final spent = provider.spentForCategory(cat.id);
      final ratio = spent / budget.limitAmount;

      if (ratio >= 1.0) {
        overBudget.add({'cat': cat, 'spent': spent, 'limit': budget.limitAmount});
      } else if (ratio >= 0.7) {
        nearBudget.add({'cat': cat, 'spent': spent, 'limit': budget.limitAmount, 'ratio': ratio});
      }
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Notifikasi Budget',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 20),
            if (overBudget.isEmpty && nearBudget.isEmpty)
              const Center(child: Text('Semua budget aman! 🎉')),
            ...overBudget.map((item) => _notifTile(
              item['cat'] as Category,
              '⚠️ Melebihi budget!',
              '${formatCurrency(item['spent'])} / ${formatCurrency(item['limit'])}',
              AppColors.cherry,
            )),
            ...nearBudget.map((item) => _notifTile(
              item['cat'] as Category,
              '🔶 Mendekati batas (${((item['ratio'] as double) * 100).toStringAsFixed(0)}%)',
              '${formatCurrency(item['spent'])} / ${formatCurrency(item['limit'])}',
              const Color(0xFFB85C00),
            )),
          ],
        ),
      ),
    );
  }

  Widget _notifTile(Category cat, String title, String sub, Color color) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: cat.color.withValues(alpha: 0.1),
        child: Icon(cat.icon, color: cat.color, size: 20),
      ),
      title: Text(cat.name,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.grey)),
        ],
      ),
    );
  }
}
