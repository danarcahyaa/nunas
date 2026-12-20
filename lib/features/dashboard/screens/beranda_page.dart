import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_containers.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_icon.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/widgets/account_sheet.dart';
import '../../inventory/data/inventory_repository.dart';
import '../../inventory/widgets/item_sheets.dart';
import '../../reports/data/report_repository.dart';
import '../../reports/logic/report_logic.dart';
import '../widgets/low_stock_preview_card.dart';
import '../widgets/stock_rings_row.dart';

class BerandaPage extends ConsumerWidget {
  const BerandaPage({super.key});

  Future<void> _quickScan(BuildContext context, WidgetRef ref) async {
    final code = await context.push<String>('/scan');
    if (code == null || !context.mounted) return;
    final list = ref.read(itemsProvider).value ?? [];
    final match = list.where((i) => i.barcode == code);
    if (match.isEmpty) {
      await showUnknownBarcodeSheet(context, ref, code);
    } else {
      await showItemDetailSheet(context, ref, match.first);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final user = ref.watch(authUserProvider);
    final itemsAsync = ref.watch(itemsProvider);
    final reportAsync = ref.watch(reportProvider(today));

    final items = itemsAsync.value ?? [];
    final lowItems = items.where((i) => i.low).toList();
    final nearMinItems = items.where((i) => i.nearMinimum).toList();
    final safeItems = items.where((i) => !i.low).toList();

    final todaySales = reportAsync.value ?? [];
    final todaySummary = computeDailyReportSummary(todaySales);
    final todayTxCount = todaySales.length;

    final heroSection = HeroSageCard(
      headlineSpans: const [
        TextSpan(text: 'Laba bersih Anda '),
        TextSpan(text: 'hari ini', style: AppTypography.heroHeadlineItalic),
      ],
      bottomMetric: CountUpRupiah(
        amount: todaySummary.profit,
        style: AppTypography.metricLarge.copyWith(color: AppColors.onSage),
      ),
      description: todayTxCount > 0
          ? 'Tercatat dari $todayTxCount transaksi penjualan hari ini.'
          : 'Belum ada penjualan hari ini. Mulai transaksi pertama Anda.',
      ctaLabel: 'Mulai Penjualan',
      onCtaTap: () => context.go('/kasir'),
    );

    final quickActionsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Menu'),
        const SizedBox(height: AppSpace.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              QuickActionTile(
                icon: AppIconKind.box,
                label: 'Barang',
                onTap: () => context.go('/barang'),
              ),
              const SizedBox(width: AppSpace.sm),
              QuickActionTile(
                icon: AppIconKind.restock,
                label: 'Restock',
                onTap: () => context.push('/restock'),
              ),
              const SizedBox(width: AppSpace.sm),
              QuickActionTile(
                icon: AppIconKind.cashier,
                label: 'Jual',
                onTap: () => context.go('/kasir'),
              ),
              const SizedBox(width: AppSpace.sm),
              QuickActionTile(
                icon: AppIconKind.scan,
                label: 'Scan',
                onTap: () => _quickScan(context, ref),
              ),
              const SizedBox(width: AppSpace.sm),
              QuickActionTile(
                icon: AppIconKind.report,
                label: 'Laporan',
                onTap: () => context.go('/laporan'),
              ),
            ],
          ),
        ),
      ],
    );

    return RefreshIndicator(
      color: AppColors.terracotta,
      backgroundColor: AppColors.surfaceRaised,
      onRefresh: () async {
        ref.invalidate(itemsProvider);
        ref.invalidate(reportProvider(today));
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.lg,
          AppSpace.xl,
          navBottomClearance(context),
        ),
        child: ResponsiveBody(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = ResponsiveBody.isDesktop(constraints.maxWidth);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EditorialHeader(
                    accountEmail: user?.email,
                    lowStockCount: lowItems.length,
                    todayTxCount: todayTxCount,
                    onAccountTap: () => showAccountSheet(context, ref),
                    onBellTap: () {
                      if (lowItems.isNotEmpty) {
                        context.go('/barang?filter=low');
                      } else {
                        showAppToast(context, 'Semua stok dalam batas aman');
                      }
                    },
                    onTxBadgeTap: () => context.go('/laporan'),
                  ),
                  const SizedBox(height: AppSpace.xxl),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: heroSection),
                        const SizedBox(width: AppSpace.xl),
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              quickActionsSection,
                              const SizedBox(height: AppSpace.xl),
                              StockRingsRow(
                                total: items.length,
                                safeCount: safeItems.length,
                                lowCount: lowItems.length,
                                nearMinCount: nearMinItems.length,
                                onOpenAll: () => context.go('/barang'),
                                onOpenLow: () => context.go('/barang?filter=low'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  else ...[
                    heroSection,
                    const SizedBox(height: AppSpace.xxl),
                    quickActionsSection,
                    const SizedBox(height: AppSpace.xxl),
                    SectionHeader(
                      title: 'Stok Anda',
                      actionLabel: 'Lihat semua',
                      onActionTap: () => context.go('/barang'),
                    ),
                    const SizedBox(height: AppSpace.md),
                    StockRingsRow(
                      total: items.length,
                      safeCount: safeItems.length,
                      lowCount: lowItems.length,
                      nearMinCount: nearMinItems.length,
                      onOpenAll: () => context.go('/barang'),
                      onOpenLow: () => context.go('/barang?filter=low'),
                    ),
                  ],
                  const SizedBox(height: AppSpace.xxl),
                  SectionHeader(
                    title: 'Perlu Perhatian',
                    actionLabel: lowItems.length > 3 ? 'Lihat semua' : null,
                    onActionTap: lowItems.length > 3
                        ? () => context.go('/barang?filter=low')
                        : null,
                  ),
                  const SizedBox(height: AppSpace.md),
                  itemsAsync.when(
                    loading: () => const SkeletonList(count: 3),
                    error: (e, _) => ErrorStateView(
                      message: '$e',
                      onRetry: () => ref.invalidate(itemsProvider),
                    ),
                    data: (all) {
                      if (all.isEmpty) {
                        return EmptyStateView(
                          title: 'Belum ada barang',
                          subtitle:
                              'Tambahkan barang pertama untuk mulai memantau stok dan penjualan.',
                          actionLabel: 'Tambah Barang',
                          onAction: () => showItemFormSheet(context, ref),
                        );
                      }
                      if (lowItems.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpace.lg),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.card),
                            border: Border.all(color: AppColors.stroke),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.sageSoft,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.badge),
                                ),
                                child: const Center(
                                  child: AppIcon(
                                    AppIconKind.check,
                                    size: 20,
                                    color: AppColors.success,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpace.md),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Semua stok aman',
                                      style: AppTypography.itemTitle,
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Belum ada barang yang turun di bawah batas minimum.',
                                      style: AppTypography.caption,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      final preview = lowItems.take(3).toList();
                      return Column(
                        children: [
                          for (var i = 0; i < preview.length; i++) ...[
                            LowStockPreviewCard(
                              item: preview[i],
                              onTap: () =>
                                  showItemDetailSheet(context, ref, preview[i]),
                              onRestock: () =>
                                  context.push('/restock?id=${preview[i].id}'),
                            ),
                            if (i < preview.length - 1)
                              const SizedBox(height: AppSpace.md),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
