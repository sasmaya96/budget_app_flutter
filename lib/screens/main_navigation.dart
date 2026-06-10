import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'transaction_list_screen.dart';
import 'budget_screen.dart';
import 'statistics_screen.dart';
import 'export_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  static const _screens = [
    DashboardScreen(),
    TransactionListScreen(),
    BudgetScreen(),
    StatisticsScreen(),
    ExportScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final currentIndex = provider.currentTabIndex;

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.cherry.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.home_rounded, Icons.home_outlined, 'Beranda', currentIndex, provider),
                _navItem(1, Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'Transaksi', currentIndex, provider),
                _navItem(2, Icons.pie_chart_rounded, Icons.pie_chart_outline_rounded, 'Budget', currentIndex, provider),
                _navItem(3, Icons.bar_chart_rounded, Icons.bar_chart_outlined, 'Statistik', currentIndex, provider),
                _navItem(4, Icons.picture_as_pdf_rounded, Icons.picture_as_pdf_outlined, 'Export', currentIndex, provider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int idx, IconData activeIcon, IconData inactiveIcon, String label, int currentIndex, BudgetProvider provider) {
    final isActive = currentIndex == idx;
    return GestureDetector(
      onTap: () => provider.setTab(idx),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.cherry.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : inactiveIcon,
              color: isActive ? AppColors.cherry : AppColors.grey,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                color: isActive ? AppColors.cherry : AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
