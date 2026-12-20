import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_containers.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_icon.dart';
import '../data/report_repository.dart';
import '../logic/report_logic.dart';
import '../widgets/date_chip.dart';
import '../widgets/profit_area_chart.dart';
import '../widgets/report_cards.dart';

class LaporanPage extends ConsumerStatefulWidget {
  const LaporanPage({super.key});

  @override
  ConsumerState<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends ConsumerState<LaporanPage> {
  static const _shortDays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  late DateTime _selectedDay;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  String _formatDate(DateTime d) {
    final dayName = _shortDays[(d.weekday - 1).clamp(0, 6)];
    final monthName = _shortMonths[(d.month - 1).clamp(0, 11)];
    return '$dayName, ${d.day} $monthName ${d.year}';
  }

  String _formatTime(dynamic raw) {
    if (raw is! String) return '--:--';
    final parsed = DateTime.tryParse(raw)?.toLocal();
    if (parsed == null) return '--:--';
    final hh = parsed.hour.toString().padLeft(2, '0');
    final mm = parsed.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDay = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final recentDays = [
      for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i)),
    ];
    final rowsAsync = ref.watch(reportProvider(_selectedDay));

    return RefreshIndicator(
      color: AppColors.terracotta,
      backgroundColor: AppColors.surfaceRaised,
      onRefresh: () async => ref.invalidate(reportProvider(_selectedDay)),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.lg,
          AppSpace.xl,
          navBottomClearance(context),
        ),
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InnerScreenHeader(
                title: 'Laporan Laba Harian',
                trailing: CircleIconButton(
                  icon: AppIconKind.calendar,
                  tooltip: 'Pilih tanggal laporan',
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < recentDays.length; i++) ...[
                      DateChip(
                        dayLabel:
                            _shortDays[(recentDays[i].weekday - 1).clamp(0, 6)],
                        dateNumber: '${recentDays[i].day}',
                        selected: recentDays[i] == _selectedDay,
                        onTap: () =>
                            setState(() => _selectedDay = recentDays[i]),
                      ),
                      if (i < recentDays.length - 1)
                        const SizedBox(width: AppSpace.sm),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.md),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppIcon(
                          AppIconKind.calendar,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Flexible(
                          child: Text(
                            _formatDate(_selectedDay),
                            style: AppTypography.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              rowsAsync.when(
                loading: () => const SkeletonList(count: 4),
                error: (e, _) => ErrorStateView(
                  message: '$e',
                  onRetry: () => ref.invalidate(reportProvider(_selectedDay)),
                ),
                data: (rows) {
                  final summary = computeDailyReportSummary(rows);

                  final heroMetric = HeroSageCard(
                    showIllustration: false,
                    headlineSpans: const [
                      TextSpan(text: 'Total Laba Bersih '),
                      TextSpan(
                        text: 'Harian',
                        style: AppTypography.heroHeadlineItalic,
                      ),
                    ],
                    bottomMetric: CountUpRupiah(
                      amount: summary.profit,
                      style: AppTypography.metricLarge.copyWith(
                        color: AppColors.onSage,
                      ),
                    ),
                    description: rows.isEmpty
                        ? 'Belum ada penjualan pada ${_formatDate(_selectedDay)}.'
                        : 'Akumulasi laba dari ${rows.length} transaksi penjualan.',
                  );

                  final kpiRow = Row(
                    children: [
                      Expanded(
                        child: SummaryStatCard(
                          label: 'Total Transaksi',
                          value: '${rows.length}',
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: SummaryStatCard(
                          label: 'Barang Terjual',
                          value: '${summary.totalQty}',
                        ),
                      ),
                    ],
                  );

                  if (rows.isEmpty) {
                    return Column(
                      children: [
                        heroMetric,
                        const SizedBox(height: AppSpace.md),
                        kpiRow,
                        const SizedBox(height: AppSpace.xl),
                        EmptyStateView(
                          title: 'Belum ada penjualan di tanggal ini',
                          subtitle:
                              'Pilih tanggal lain di atas atau catat transaksi baru melalui menu Kasir.',
                          actionLabel: 'Pilih Tanggal Lain',
                          onAction: _pickDate,
                        ),
                      ],
                    );
                  }

                  final summaryTab = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tren Laba per Transaksi',
                        style: AppTypography.sectionTitle,
                      ),
                      const SizedBox(height: AppSpace.md),
                      ProfitAreaChart(values: summary.profitSeries),
                      const SizedBox(height: AppSpace.lg),
                      Container(
                        padding: const EdgeInsets.all(AppSpace.lg),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          border: Border.all(color: AppColors.stroke),
                        ),
                        child: Column(
                          children: [
                            BreakdownRow(
                              label: 'Total Omzet',
                              value: formatRp(summary.revenue),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpace.md,
                              ),
                              child: Divider(height: 1, color: AppColors.stroke),
                            ),
                            BreakdownRow(
                              label: 'Total Harga Pokok (HPP)',
                              value: formatRp(summary.totalCost),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpace.md,
                              ),
                              child: Divider(height: 1, color: AppColors.stroke),
                            ),
                            BreakdownRow(
                              label: 'Laba Bersih',
                              value: formatRp(summary.profit),
                              valueColor: summary.profit > 0
                                  ? AppColors.success
                                  : (summary.profit < 0
                                      ? AppColors.danger
                                      : AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );

                  final historyTab = Column(
                    children: [
                      for (var i = 0; i < rows.length; i++) ...[
                        SaleHistoryCard(
                          name: '${rows[i]['items']?['name'] ?? '-'}',
                          qty: (rows[i]['qty'] as int?) ?? 0,
                          sellPrice: (rows[i]['sell_price'] as int?) ?? 0,
                          cost: (rows[i]['cost'] as int?) ?? 0,
                          profit: (rows[i]['profit'] as int?) ?? 0,
                          timeLabel: _formatTime(rows[i]['created_at']),
                        ),
                        if (i < rows.length - 1)
                          const SizedBox(height: AppSpace.md),
                      ],
                    ],
                  );

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final isDesktop =
                          ResponsiveBody.isDesktop(constraints.maxWidth);
                      if (isDesktop) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Column(
                                children: [
                                  heroMetric,
                                  const SizedBox(height: AppSpace.md),
                                  kpiRow,
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpace.xl),
                            Expanded(
                              flex: 6,
                              child: Column(
                                children: [
                                  SegmentedTabs(
                                    labels: const ['Ringkasan', 'Riwayat'],
                                    selectedIndex: _tabIndex,
                                    onChanged: (i) =>
                                        setState(() => _tabIndex = i),
                                  ),
                                  const SizedBox(height: AppSpace.lg),
                                  _tabIndex == 0 ? summaryTab : historyTab,
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          heroMetric,
                          const SizedBox(height: AppSpace.md),
                          kpiRow,
                          const SizedBox(height: AppSpace.xl),
                          SegmentedTabs(
                            labels: const ['Ringkasan', 'Riwayat'],
                            selectedIndex: _tabIndex,
                            onChanged: (i) => setState(() => _tabIndex = i),
                          ),
                          const SizedBox(height: AppSpace.lg),
                          _tabIndex == 0 ? summaryTab : historyTab,
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
