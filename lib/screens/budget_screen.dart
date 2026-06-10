import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final expCats = provider.expenseCategories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Bulanan'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Ringkasan Bulan Ini
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.olive, AppColors.oliveLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.olive.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_month_rounded, color: AppColors.butter, size: 32),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatMonth(DateTime.now()),
                      style: const TextStyle(
                        color: AppColors.butter,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Total Pengeluaran: ${formatCurrency(provider.thisMonthExpense)}',
                      style: TextStyle(
                        color: AppColors.butter.withValues(alpha: 0.9),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          SectionHeader(
            title: 'Budget per Kategori',
            actionLabel: 'Tambah',
            onAction: () => _showSetBudgetSheet(context, provider, null),
          ),
          const SizedBox(height: 12),

          if (provider.budgets.isEmpty)
            _emptyBudget(context, provider)
          else
            ...expCats
                .where((c) => provider.getBudgetForCategory(c.id) != null)
                .map((cat) {
              final spent = provider.spentForCategory(cat.id);
              final budget = provider.getBudgetForCategory(cat.id)!;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onLongPress: () => _showEditDeleteBudget(context, provider, cat, budget),
                  child: BudgetProgressCard(
                    category: cat,
                    spent: spent,
                    limit: budget.limitAmount,
                  ),
                ),
              );
            }),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          const Text(
            'Kategori Belum Di-Budget',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.grey),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: expCats
                .where((c) => provider.getBudgetForCategory(c.id) == null)
                .map((cat) => ActionChip(
                      onPressed: () => _showSetBudgetSheet(context, provider, cat),
                      avatar: Icon(cat.icon, size: 14, color: cat.color),
                      label: Text(cat.name),
                      backgroundColor: AppColors.white,
                    ))
                .toList(),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _emptyBudget(BuildContext context, BudgetProvider provider) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.oatDark),
      ),
      child: Column(
        children: [
          const Icon(Icons.pie_chart_outline_rounded, size: 64, color: AppColors.oatDark),
          const SizedBox(height: 16),
          const Text(
            'Belum ada budget',
            style: TextStyle(color: AppColors.black, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Atur batas pengeluaranmu agar keuangan lebih terkontrol.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.grey, fontSize: 13),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _showSetBudgetSheet(context, provider, null),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Mulai Atur Budget'),
          ),
        ],
      ),
    );
  }

  void _showSetBudgetSheet(BuildContext context, BudgetProvider provider, Category? preSelected) {
    final amountCtrl = TextEditingController();
    Category? selected = preSelected;

    // Prefill jika kategori sudah memiliki budget (mode edit)
    if (selected != null) {
      final existing = provider.getBudgetForCategory(selected!.id);
      if (existing != null) {
        amountCtrl.text = existing.limitAmount.toStringAsFixed(0);
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: StatefulBuilder(
          builder: (context, setSheetState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                selected == null ? 'Set Budget Kategori' : 'Set Budget: ${selected!.name}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 20),
              if (preSelected == null) ...[
                const Text('Pilih Kategori', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 45,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: provider.expenseCategories.map((cat) {
                      final isSel = selected?.id == cat.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat.name),
                          selected: isSel,
                          onSelected: (_) {
                            setSheetState(() => selected = cat);
                            // Update text jika kategori yang baru dipilih sudah ada budgetnya
                            final b = provider.getBudgetForCategory(cat.id);
                            amountCtrl.text = b != null ? b.limitAmount.toStringAsFixed(0) : '';
                          },
                          avatar: Icon(cat.icon, size: 16, color: isSel ? Colors.white : cat.color),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
              ],
              TextField(
                controller: amountCtrl,
                decoration: const InputDecoration(
                  labelText: 'Batas Maksimal (Rp)',
                  prefixText: 'Rp ',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofocus: true,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (selected == null) return;
                  final amount = double.tryParse(amountCtrl.text) ?? 0;
                  if (amount <= 0) return;
                  provider.setBudget(categoryId: selected!.id, limit: amount);
                  Navigator.pop(context);
                },
                child: const Text('Simpan Pengaturan'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditDeleteBudget(BuildContext context, BudgetProvider provider, Category cat, Budget budget) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.oatDark, borderRadius: BorderRadius.circular(2))),
            ListTile(
              leading: Icon(cat.icon, color: cat.color),
              title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Budget saat ini: ${formatCurrency(budget.limitAmount)}'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.edit_rounded, color: AppColors.olive),
              title: const Text('Ubah Batas Budget'),
              onTap: () {
                Navigator.pop(context);
                _showSetBudgetSheet(context, provider, cat);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: AppColors.cherry),
              title: const Text('Hapus Budget'),
              onTap: () {
                provider.deleteBudget(budget.id);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
