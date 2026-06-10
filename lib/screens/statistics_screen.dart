// ============================================================
// FILE: statistics_screen.dart (PERBAIKAN)
// ============================================================

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  /// Index slice yang sedang aktif/ditap; -1 berarti tidak ada.
  int _activeIndex = -1;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik Keuangan'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Kategori'),
            Tab(text: 'Tren'),
          ],
          indicatorColor: AppColors.butter,
          labelColor: AppColors.butter,
          unselectedLabelColor: AppColors.butter.withValues(alpha: 0.5),
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildPieTab(),
          _buildBarTab(),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // TAB 1 — PIE CHART
  // ─────────────────────────────────────────────────────────────────

  Widget _buildPieTab() {
    final provider = context.watch<BudgetProvider>();
    final expByCategory = provider.thisMonthExpenseByCategory;
    final total = expByCategory.values.fold(0.0, (s, v) => s + v);

    if (expByCategory.isEmpty) {
      return _emptyState('Belum ada data pengeluaran bulan ini');
    }

    // Urutkan dari terbesar ke terkecil agar pie lebih mudah dibaca.
    final entries = expByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Chart card ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: _kCardDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: judul + total
                Text(
                  'Komposisi Pengeluaran ${formatMonth(DateTime.now())}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  formatCurrency(total),
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.cherry),
                ),
                const SizedBox(height: 20),

                // ── Donut + legend ────────────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Donut dengan ikon overlay (FIXED: touch handling)
                    SizedBox(
                      width: 180,
                      height: 180,
                      child: _PieWithIcons(
                        entries: entries,
                        provider: provider,
                        total: total,
                        activeIndex: _activeIndex,
                        onTap: (idx) {
                          if (!mounted) return;
                          setState(() {
                            _activeIndex = idx == _activeIndex ? -1 : idx;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Legend dengan progress bar mini (FIXED: icons)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: entries.asMap().entries.map((e) {
                          final cat = provider.getCategoryById(e.value.key);
                          final pct = e.value.value / total;
                          final isActive = e.key == _activeIndex;
                          return GestureDetector(
                            onTap: () {
                              if (!mounted) return;
                              setState(
                                  () => _activeIndex = isActive ? -1 : e.key);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              margin: const EdgeInsets.symmetric(vertical: 3),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 6),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? (cat?.color ?? AppColors.grey)
                                        .withValues(alpha: 0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  // FIXED: Chip ikon dengan ukuran lebih besar dan jelas
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: (cat?.color ?? AppColors.grey)
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      cat?.icon ?? Icons.category,
                                      color: cat?.color ?? AppColors.grey,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                cat?.name ?? 'Lainnya',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: isActive
                                                      ? AppColors.black
                                                      : AppColors.grey,
                                                  fontWeight: isActive
                                                      ? FontWeight.w600
                                                      : FontWeight.normal,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Text(
                                              '${(pct * 100).toStringAsFixed(0)}%',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: cat?.color ??
                                                    AppColors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        // Progress mini
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(3),
                                          child: LinearProgressIndicator(
                                            value: pct,
                                            minHeight: 4,
                                            backgroundColor: AppColors.oatDark
                                                .withValues(alpha: 0.2),
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              cat?.color ?? AppColors.grey,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Detail card beranimasi
                _AnimatedDetailCard(
                  activeIndex: _activeIndex,
                  entries: entries,
                  provider: provider,
                  total: total,
                ),
              ],
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // TAB 2 — BAR CHART (tetap sama)
  // ─────────────────────────────────────────────────────────────────

  Widget _buildBarTab() {
    final provider = context.watch<BudgetProvider>();
    final summary = provider.last6MonthsSummary;

    final maxY = summary.fold<double>(
        0.0,
        (prev, m) => [
              prev,
              (m['income'] as num).toDouble(),
              (m['expense'] as num).toDouble(),
            ].reduce((a, b) => a > b ? a : b));

    if (maxY == 0) {
      return _emptyState('Belum ada data transaksi 6 bulan terakhir');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: _kCardDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Arus Kas (6 Bulan)',
                    style:
                        TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _legendDot(AppColors.olive, 'Pemasukan'),
                    const SizedBox(width: 20),
                    _legendDot(AppColors.cherry, 'Pengeluaran'),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 230,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY * 1.25,
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (group) =>
                              AppColors.black.withValues(alpha: 0.85),
                          tooltipRoundedRadius: 8,
                          tooltipPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          getTooltipItem: (group, groupIdx, rod, rodIdx) {
                            final label =
                                rodIdx == 0 ? 'Pemasukan' : 'Pengeluaran';
                            return BarTooltipItem(
                              '$label\n',
                              const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600),
                              children: [
                                TextSpan(
                                  text: formatCurrency(rod.toY),
                                  style: TextStyle(
                                    color: rodIdx == 0
                                        ? AppColors.olive
                                        : AppColors.cherry,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (val, meta) {
                              final idx = val.toInt();
                              if (idx < 0 || idx >= summary.length) {
                                return const SizedBox();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  formatShortMonth(
                                      summary[idx]['month'] as DateTime),
                                  style: const TextStyle(
                                      fontSize: 10, color: AppColors.grey),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: maxY / 4,
                        getDrawingHorizontalLine: (val) => const FlLine(
                          color: AppColors.oatDark,
                          strokeWidth: 0.5,
                          dashArray: [4, 4],
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: summary.asMap().entries.map((e) {
                        return BarChartGroupData(
                          x: e.key,
                          groupVertically: false,
                          barsSpace: 4,
                          barRods: [
                            BarChartRodData(
                              toY: (e.value['income'] as num).toDouble(),
                              color: AppColors.olive.withValues(alpha: 0.85),
                              width: 13,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(5)),
                              backDrawRodData: BackgroundBarChartRodData(
                                show: true,
                                toY: maxY * 1.25,
                                color:
                                    AppColors.oatDark.withValues(alpha: 0.15),
                              ),
                            ),
                            BarChartRodData(
                              toY: (e.value['expense'] as num).toDouble(),
                              color: AppColors.cherry.withValues(alpha: 0.85),
                              width: 13,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(5)),
                              backDrawRodData: BackgroundBarChartRodData(
                                show: true,
                                toY: maxY * 1.25,
                                color:
                                    AppColors.oatDark.withValues(alpha: 0.15),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                    swapAnimationDuration: const Duration(milliseconds: 500),
                    swapAnimationCurve: Curves.easeOutQuart,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Riwayat Bulanan'),
          const SizedBox(height: 10),
          Container(
            decoration: _kCardDecoration,
            child: Column(
              children: summary.reversed.toList().asMap().entries.map((e) {
                final m = e.value;
                final double inc = (m['income'] as num).toDouble();
                final double exp = (m['expense'] as num).toDouble();
                final double net = inc - exp;
                final DateTime date = m['month'] as DateTime;
                final bool isPositive = net >= 0;
                final isLast = e.key == summary.length - 1;

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: (isPositive
                                      ? AppColors.olive
                                      : AppColors.cherry)
                                  .withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isPositive
                                  ? Icons.trending_up_rounded
                                  : Icons.trending_down_rounded,
                              color: isPositive
                                  ? AppColors.olive
                                  : AppColors.cherry,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formatMonth(date),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    _miniTag('↑ ${formatCurrency(inc)}',
                                        AppColors.olive),
                                    const SizedBox(width: 6),
                                    _miniTag('↓ ${formatCurrency(exp)}',
                                        AppColors.cherry),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${isPositive ? '+' : '−'} ${formatCurrency(net.abs())}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                  color: isPositive
                                      ? AppColors.olive
                                      : AppColors.cherry,
                                ),
                              ),
                              Text(
                                isPositive ? 'surplus' : 'defisit',
                                style: const TextStyle(
                                    fontSize: 10, color: AppColors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!isLast)
                      const Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: AppColors.oatDark),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.grey)),
      ],
    );
  }

  Widget _miniTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style:
            TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _emptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.oatDark.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.bar_chart_rounded,
                size: 36, color: AppColors.grey),
          ),
          const SizedBox(height: 16),
          Text(msg,
              style: const TextStyle(color: AppColors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// _PieWithIcons - FIXED: Touch handling sekarang berfungsi dengan baik
// ═══════════════════════════════════════════════════════════════════

class _PieWithIcons extends StatelessWidget {
  const _PieWithIcons({
    required this.entries,
    required this.provider,
    required this.total,
    required this.activeIndex,
    required this.onTap,
  });

  final List<MapEntry<String, double>> entries;
  final BudgetProvider provider;
  final double total;
  final int activeIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    // FIXED: Stack dengan positioned widget untuk menampilkan ikon di atas pie
    // tanpa menghalangi touch events dari pie chart
    return Stack(
      alignment: Alignment.center,
      children: [
        // Pie chart dengan touch handling
        PieChart(
          PieChartData(
            pieTouchData: PieTouchData(
              touchCallback: (FlTouchEvent event, pieTouchResponse) {
                if (!event.isInterestedForInteractions ||
                    pieTouchResponse == null ||
                    pieTouchResponse.touchedSection == null) {
                  onTap(-1);
                  return;
                }
                final sectionIndex =
                    pieTouchResponse.touchedSection!.touchedSectionIndex;
                onTap(sectionIndex);
              },
            ),
            sections: entries.asMap().entries.map((e) {
              final idx = e.key;
              final entry = e.value;
              final cat = provider.getCategoryById(entry.key);
              final isTouched = idx == activeIndex;
              return PieChartSectionData(
                value: entry.value,
                color: (cat?.color ?? AppColors.grey).withValues(
                  alpha: (activeIndex == -1 || isTouched) ? 1.0 : 0.5,
                ),
                radius: isTouched ? 68 : 54,
                title: '',
              );
            }).toList(),
            sectionsSpace: 2,
            centerSpaceRadius: 42,
          ),
        ),

        // Overlay icons - only visual, not blocking touches
        IgnorePointer(
          child: CustomPaint(
            size: const Size(180, 180),
            painter: _PieIconPainter(
              entries: entries,
              provider: provider,
              total: total,
              activeIndex: activeIndex,
            ),
          ),
        ),

        // Center label
        _centerLabel(),
      ],
    );
  }

  Widget _centerLabel() {
    if (activeIndex >= 0 && activeIndex < entries.length) {
      final cat = provider.getCategoryById(entries[activeIndex].key);
      final pct = entries[activeIndex].value / total * 100;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            cat?.name ?? 'Lainnya',
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.black),
            textAlign: TextAlign.center,
          ),
          Text(
            '${pct.toStringAsFixed(1)}%',
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: AppColors.cherry),
          ),
        ],
      );
    }
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Total', style: TextStyle(fontSize: 10, color: AppColors.grey)),
        Text('bulan ini',
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.black)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// CustomPainter untuk ikon - FIXED: lebih robust
// ─────────────────────────────────────────────────────────────────

class _PieIconPainter extends CustomPainter {
  _PieIconPainter({
    required this.entries,
    required this.provider,
    required this.total,
    required this.activeIndex,
  });

  final List<MapEntry<String, double>> entries;
  final BudgetProvider provider;
  final double total;
  final int activeIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    const outerR = 54.0;
    const innerR = 42.0;
    const iconR = (outerR + innerR) / 2 + 4;

    double startAngle = -math.pi / 2;

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final sweep = (entry.value / total) * 2 * math.pi;

      // Skip slices that are too small (less than 7%)
      final pct = entry.value / total * 100;
      if (pct < 7) {
        startAngle += sweep;
        continue;
      }

      final midAngle = startAngle + sweep / 2;
      startAngle += sweep;

      final cat = provider.getCategoryById(entry.key);
      final isActive = i == activeIndex;
      final popOffset = isActive ? 6.0 : 0.0;
      final ix = cx + math.cos(midAngle) * (iconR + popOffset);
      final iy = cy + math.sin(midAngle) * (iconR + popOffset);

      final iconData = cat?.icon ?? Icons.category;

      // FIXED: Better icon rendering
      final textStyle = TextStyle(
        fontSize: 16,
        fontFamily: iconData.fontFamily,
        package: iconData.fontPackage,
        color: Colors.white,
        shadows: [
          Shadow(
            offset: const Offset(0.5, 0.5),
            blurRadius: 2,
            color: Colors.black.withValues(alpha: 0.3),
          ),
        ],
      );

      final tp = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(iconData.codePoint),
          style: textStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(
        canvas,
        Offset(ix - tp.width / 2, iy - tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(_PieIconPainter old) =>
      old.activeIndex != activeIndex || old.entries != entries;
}

// ═══════════════════════════════════════════════════════════════════
// _AnimatedDetailCard - tetap sama
// ═══════════════════════════════════════════════════════════════════

class _AnimatedDetailCard extends StatelessWidget {
  const _AnimatedDetailCard({
    required this.activeIndex,
    required this.entries,
    required this.provider,
    required this.total,
  });

  final int activeIndex;
  final List<MapEntry<String, double>> entries;
  final BudgetProvider provider;
  final double total;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.15),
            end: Offset.zero,
          ).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: activeIndex >= 0 && activeIndex < entries.length
          ? _buildActiveCard(context)
          : _buildPlaceholder(),
    );
  }

  Widget _buildActiveCard(BuildContext context) {
    final entry = entries[activeIndex];
    final cat = provider.getCategoryById(entry.key);
    final pct = entry.value / total;
    final color = cat?.color ?? AppColors.grey;

    return Container(
      key: ValueKey(activeIndex),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(cat?.icon ?? Icons.category, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cat?.name ?? 'Lainnya',
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700, color: color),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 5,
                    backgroundColor: color.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(pct * 100).toStringAsFixed(1)}% dari total pengeluaran',
                  style: const TextStyle(fontSize: 10, color: AppColors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            formatCurrency(entry.value),
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w900, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      key: const ValueKey(-1),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.oatDark.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.touch_app_rounded, size: 16, color: AppColors.grey),
          SizedBox(width: 6),
          Text(
            'Tap slice atau kategori untuk melihat detail',
            style: TextStyle(fontSize: 12, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}

const BoxDecoration _kCardDecoration = BoxDecoration(
  color: AppColors.white,
  borderRadius: BorderRadius.all(Radius.circular(16)),
  border: Border.fromBorderSide(
    BorderSide(color: AppColors.oatDark),
  ),
);
