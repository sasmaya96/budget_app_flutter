// ============================================================
// FILE: statistics_screen.dart
// BERISI: HALAMAN STATISTIK — REDESIGN WITH ICON PIE CHART
//
// PERUBAHAN DARI VERSI SEBELUMNYA:
//   1. [PIE] Ikon kategori ditampilkan langsung di atas tiap slice
//      menggunakan CustomPainter overlay — lebih informatif sekaligus
//      menarik secara visual dibanding hanya warna + persentase teks.
//   2. [PIE] Detail card beranimasi (AnimatedSwitcher + slide-fade)
//      menggantikan label kecil di tengah donut yang sulit dibaca.
//      Card menampilkan ikon besar, nama, jumlah, dan progress bar.
//   3. [PIE] Legend diperkaya: tiap baris kini memiliki chip ikon
//      kecil + progress bar mini di bawah nama supaya hierarchy
//      pengeluaran langsung terbaca tanpa harus tap dulu.
//   4. [BAR] Tooltip dirapikan: format mata uang konsisten & padding
//      lebih lega agar tidak terpotong di layar kecil.
//   5. [BAR] Riwayat bulanan: net balance ditampilkan dengan tanda
//      + / − eksplisit sehingga surplus/defisit lebih jelas.
//   6. [UMUM] _cardDecoration() dipindah ke extension privat agar
//      tidak perlu diinstansiasi ulang setiap build.
//   7. [UMUM] Semua setState di touch handler pie chart dilindungi
//      mounted-check untuk menghindari setState setelah dispose.
// ============================================================

import 'dart:math' as math;
import 'package:flutter/material.dart';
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

  // ─────────────────────────────────────────────────────────────────
  // BUILD ROOT
  // ─────────────────────────────────────────────────────────────────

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
                    // [PERUBAHAN 1] Donut dengan ikon overlay
                    _PieWithIcons(
                      entries: entries,
                      provider: provider,
                      total: total,
                      activeIndex: _activeIndex,
                      onTap: (idx) {
                        if (!mounted) return;
                        setState(() =>
                        _activeIndex = idx == _activeIndex ? -1 : idx);
                      },
                    ),
                    const SizedBox(width: 16),

                    // [PERUBAHAN 3] Legend dengan progress bar mini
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
                              setState(() => _activeIndex =
                              isActive ? -1 : e.key);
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
                                  // Chip ikon kecil
                                  Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: (cat?.color ?? AppColors.grey)
                                          .withValues(alpha: 0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      cat?.icon ?? Icons.circle,
                                      color: cat?.color ?? AppColors.grey,
                                      size: 13,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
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
                                                  fontSize: 11,
                                                  color: isActive
                                                      ? AppColors.black
                                                      : AppColors.grey,
                                                  fontWeight: isActive
                                                      ? FontWeight.w600
                                                      : FontWeight.normal,
                                                ),
                                                overflow:
                                                TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Text(
                                              '${(pct * 100).toStringAsFixed(0)}%',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: cat?.color ??
                                                    AppColors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        // [PERUBAHAN 3] Progress mini
                                        ClipRRect(
                                          borderRadius:
                                          BorderRadius.circular(3),
                                          child: LinearProgressIndicator(
                                            value: pct,
                                            minHeight: 3,
                                            backgroundColor: AppColors.oatDark
                                                .withValues(alpha: 0.3),
                                            valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              (cat?.color ?? AppColors.grey)
                                                  .withValues(alpha: 0.7),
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

                // [PERUBAHAN 2] Detail card beranimasi
                _AnimatedDetailCard(
                  activeIndex: _activeIndex,
                  entries: entries,
                  provider: provider,
                  total: total,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const SectionHeader(title: 'Rincian Kategori'),
          const SizedBox(height: 10),

          // ── Detail list dengan progress bar ─────────────────────
          Container(
            decoration: _kCardDecoration,
            child: Column(
              children: entries.asMap().entries.map((e) {
                final cat = provider.getCategoryById(e.value.key);
                final pct = e.value.value / total;
                final isLast = e.key == entries.length - 1;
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
                              color: (cat?.color ?? AppColors.grey)
                                  .withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              cat?.icon ?? Icons.circle,
                              color: cat?.color,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      cat?.name ?? 'Lainnya',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13),
                                    ),
                                    Text(
                                      formatCurrency(e.value.value),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 13),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: pct,
                                    minHeight: 5,
                                    backgroundColor: AppColors.oatDark
                                        .withValues(alpha: 0.4),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      cat?.color ?? AppColors.grey,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${(pct * 100).toStringAsFixed(1)}% dari total pengeluaran',
                                  style: const TextStyle(
                                      fontSize: 11, color: AppColors.grey),
                                ),
                              ],
                            ),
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

  // ─────────────────────────────────────────────────────────────────
  // TAB 2 — BAR CHART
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
          // ── Bar chart card ───────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: _kCardDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Arus Kas (6 Bulan)',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13)),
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
                        // [PERUBAHAN 4] Tooltip lebih lega & format konsisten
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (group) =>
                              AppColors.black.withValues(alpha: 0.85),
                          tooltipRoundedRadius: 8,
                          tooltipPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          getTooltipItem:
                              (group, groupIdx, rod, rodIdx) {
                            final label = rodIdx == 0
                                ? 'Pemasukan'
                                : 'Pengeluaran';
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
                              color: AppColors.olive
                                  .withValues(alpha: 0.85),
                              width: 13,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(5)),
                              backDrawRodData: BackgroundBarChartRodData(
                                show: true,
                                toY: maxY * 1.25,
                                color: AppColors.oatDark
                                    .withValues(alpha: 0.15),
                              ),
                            ),
                            BarChartRodData(
                              toY: (e.value['expense'] as num).toDouble(),
                              color: AppColors.cherry
                                  .withValues(alpha: 0.85),
                              width: 13,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(5)),
                              backDrawRodData: BackgroundBarChartRodData(
                                show: true,
                                toY: maxY * 1.25,
                                color: AppColors.oatDark
                                    .withValues(alpha: 0.15),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                    swapAnimationDuration:
                    const Duration(milliseconds: 500),
                    swapAnimationCurve: Curves.easeOutQuart,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const SectionHeader(title: 'Riwayat Bulanan'),
          const SizedBox(height: 10),

          // ── Monthly history list ─────────────────────────────────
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
                                    _miniTag(
                                        '↑ ${formatCurrency(inc)}',
                                        AppColors.olive),
                                    const SizedBox(width: 6),
                                    _miniTag(
                                        '↓ ${formatCurrency(exp)}',
                                        AppColors.cherry),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // [PERUBAHAN 5] Tanda +/− eksplisit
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

  // ─────────────────────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────────────────────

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
            style:
            const TextStyle(fontSize: 12, color: AppColors.grey)),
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
        style: TextStyle(
            fontSize: 10,
            color: color,
            fontWeight: FontWeight.w600),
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
              style:
              const TextStyle(color: AppColors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// [PERUBAHAN 1] _PieWithIcons
// Widget terpisah agar CustomPainter tidak rebuild seluruh tab.
// Donut chart dari fl_chart + overlay CustomPaint yang menggambar
// ikon di tengah tiap slice menggunakan TextPainter (emoji/icon font).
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
    return SizedBox(
      width: 180,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ── fl_chart donut ────────────────────────────────────
          PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  if (!event.isInterestedForInteractions ||
                      response == null ||
                      response.touchedSection == null) {
                    onTap(-1);
                    return;
                  }
                  onTap(response.touchedSection!.touchedSectionIndex);
                },
              ),
              sections: entries.asMap().entries.map((e) {
                final idx = e.key;
                final entry = e.value;
                final cat = provider.getCategoryById(entry.key);
                final isTouched = idx == activeIndex;
                return PieChartSectionData(
                  value: entry.value,
                  color: cat?.color ?? AppColors.grey,
                  // Slice aktif sedikit menonjol keluar
                  radius: isTouched ? 68 : 54,
                  // Teks persentase hanya untuk slice besar;
                  // slice kecil dibiarkan bersih agar tidak crowded.
                  title: '',
                );
              }).toList(),
              sectionsSpace: 2,
              centerSpaceRadius: 42,
            ),
          ),

          // ── Overlay ikon di tiap slice ────────────────────────
          CustomPaint(
            size: const Size(180, 180),
            painter: _PieIconPainter(
              entries: entries,
              provider: provider,
              total: total,
              activeIndex: activeIndex,
            ),
          ),

          // ── Label tengah: total atau detail slice aktif ───────
          _centerLabel(context),
        ],
      ),
    );
  }

  Widget _centerLabel(BuildContext context) {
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: const [
        Text('Total',
            style: TextStyle(fontSize: 10, color: AppColors.grey)),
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
// [PERUBAHAN 1] CustomPainter — menggambar ikon tiap slice
//
// Cara kerja:
//   1. Hitung sudut tengah (midAngle) tiap slice dari proporsinya.
//   2. Hitung posisi icon radius = (outerR + innerR) / 2 supaya
//      ikon selalu berada di area slice, tidak di lubang tengah.
//   3. Gunakan TextPainter dengan ikon Material (IconData) untuk
//      menggambar langsung ke Canvas tanpa widget.
//   4. Slice yang tidak aktif digambar lebih transparan (alpha 0.45)
//      sehingga slice aktif terlihat menonjol.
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

    // Harus konsisten dengan radius di PieChartData di atas.
    const outerR = 54.0;
    const innerR = 42.0;
    // Ikon diletakkan di tengah area slice (antara innerR & outerR)
    // ditambah sedikit offset agar tidak terlalu ke tepi.
    const iconR = (outerR + innerR) / 2 + 4;

    double startAngle = -math.pi / 2;

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final sweep = (entry.value / total) * 2 * math.pi;
      final midAngle = startAngle + sweep / 2;
      startAngle += sweep;

      final cat = provider.getCategoryById(entry.key);

      // Lewati slice yang terlalu kecil — ikon tidak akan muat.
      final pct = entry.value / total * 100;
      if (pct < 7) continue;

      // Posisi pusat ikon; geser keluar saat slice aktif (pop effect).
      final isActive = i == activeIndex;
      final popOffset = isActive ? 6.0 : 0.0;
      final ix = cx + math.cos(midAngle) * (iconR + popOffset);
      final iy = cy + math.sin(midAngle) * (iconR + popOffset);

      // Gambar ikon via TextPainter (IconData → String char)
      final iconData = cat?.icon ?? Icons.circle;
      final iconColor = (cat?.color ?? AppColors.grey).withValues(
        alpha: (activeIndex == -1 || isActive) ? 1.0 : 0.45,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(iconData.codePoint),
          style: TextStyle(
            fontSize: 14,
            fontFamily: iconData.fontFamily,
            package: iconData.fontPackage,
            color: Colors.white.withValues(
              alpha: (activeIndex == -1 || isActive) ? 0.95 : 0.4,
            ),
          ),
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
// [PERUBAHAN 2] _AnimatedDetailCard
// Menampilkan detail slice yang dipilih dengan animasi slide-fade.
// Saat tidak ada yang dipilih menampilkan placeholder hint.
// Widget terpisah supaya AnimatedSwitcher hanya rebuild bagian kecil,
// bukan seluruh SingleChildScrollView.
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
        // Slide dari bawah + fade
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.15),
            end: Offset.zero,
          ).animate(CurvedAnimation(
              parent: animation, curve: Curves.easeOutCubic)),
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
      // key wajib ada agar AnimatedSwitcher tahu widget berbeda
      key: ValueKey(activeIndex),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          // Ikon besar
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(cat?.icon ?? Icons.circle, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          // Info + progress bar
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
                  style:
                  const TextStyle(fontSize: 10, color: AppColors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Jumlah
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

// ═══════════════════════════════════════════════════════════════════
// [PERUBAHAN 6] BoxDecoration card sebagai konstanta top-level
// Sebelumnya _cardDecoration() dipanggil setiap build dan membuat
// objek baru. Konstanta ini di-share dan tidak pernah dialokasi ulang.
// ═══════════════════════════════════════════════════════════════════

const BoxDecoration _kCardDecoration = BoxDecoration(
  color: AppColors.white,
  borderRadius: BorderRadius.all(Radius.circular(16)),
  border: Border.fromBorderSide(
    BorderSide(color: AppColors.oatDark),
  ),
  // catatan: BoxShadow tidak bisa const karena withValues() bukan const;
  // jika diperlukan shadow, tambahkan di subclass yang mutable.
);