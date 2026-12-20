import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_containers.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_icon.dart';
import '../data/inventory_repository.dart';
import '../widgets/barang_card.dart';
import '../widgets/item_sheets.dart';

class BarangPage extends ConsumerStatefulWidget {
  final bool initialLowOnly;

  const BarangPage({super.key, this.initialLowOnly = false});

  @override
  ConsumerState<BarangPage> createState() => _BarangPageState();
}

class _BarangPageState extends ConsumerState<BarangPage> {
  final _searchCtrl = TextEditingController();
  late int _tabIndex;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialLowOnly ? 1 : 0;
  }

  @override
  void didUpdateWidget(covariant BarangPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialLowOnly != oldWidget.initialLowOnly) {
      _tabIndex = widget.initialLowOnly ? 1 : 0;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanToFilterOrAdd() async {
    final code = await context.push<String>('/scan');
    if (code == null || !mounted) return;
    final items = ref.read(itemsProvider).value ?? [];
    final match = items.where((i) => i.barcode == code);
    if (match.isEmpty) {
      await showUnknownBarcodeSheet(context, ref, code);
    } else {
      await showItemDetailSheet(context, ref, match.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(itemsProvider);
    final query = _searchCtrl.text.trim().toLowerCase();

    return Stack(
      children: [
        RefreshIndicator(
          color: AppColors.terracotta,
          backgroundColor: AppColors.surfaceRaised,
          onRefresh: () async => ref.invalidate(itemsProvider),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              AppSpace.xl,
              AppSpace.lg,
              AppSpace.xl,
              navBottomClearance(context, extra: 76),
            ),
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InnerScreenHeader(
                    title: 'Daftar Barang',
                    trailing: CircleIconButton(
                      icon: AppIconKind.restock,
                      tooltip: 'Buka halaman restock',
                      onTap: () => context.push('/restock'),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Cari nama barang atau barcode',
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(14),
                        child: AppIcon(
                          AppIconKind.search,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (query.isNotEmpty)
                            Tooltip(
                              message: 'Hapus pencarian',
                              child: IconButton(
                                onPressed: () =>
                                    setState(() => _searchCtrl.clear()),
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                icon: const AppIcon(
                                  AppIconKind.close,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          Tooltip(
                            message: 'Scan barcode barang',
                            child: IconButton(
                              onPressed: _scanToFilterOrAdd,
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              icon: const AppIcon(AppIconKind.scan, size: 22),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  SegmentedTabs(
                    labels: const ['Semua', 'Stok Rendah'],
                    selectedIndex: _tabIndex,
                    onChanged: (i) => setState(() => _tabIndex = i),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  itemsAsync.when(
                    loading: () => const SkeletonList(count: 5),
                    error: (e, _) => ErrorStateView(
                      message: '$e',
                      onRetry: () => ref.invalidate(itemsProvider),
                    ),
                    data: (items) {
                      final filtered = items.where((item) {
                        if (_tabIndex == 1 && !item.low) return false;
                        if (query.isEmpty) return true;
                        final nameHit =
                            item.name.toLowerCase().contains(query);
                        final bcHit =
                            (item.barcode ?? '').toLowerCase().contains(query);
                        return nameHit || bcHit;
                      }).toList();

                      if (items.isEmpty) {
                        return EmptyStateView(
                          title: 'Belum ada barang',
                          subtitle:
                              'Tambahkan barang toko agar stok, harga jual, dan HPP tercatat otomatis.',
                          actionLabel: 'Tambah Barang',
                          onAction: () => showItemFormSheet(context, ref),
                        );
                      }

                      if (filtered.isEmpty) {
                        return EmptyStateView(
                          title: _tabIndex == 1
                              ? 'Tidak ada stok rendah'
                              : 'Barang tidak ditemukan',
                          subtitle: _tabIndex == 1
                              ? 'Semua barang saat ini berada di atas batas stok minimum.'
                              : 'Coba kata kunci lain atau scan barcode untuk menambahkan.',
                          actionLabel: _tabIndex == 1
                              ? 'Lihat Semua Barang'
                              : 'Reset Pencarian',
                          onAction: () {
                            setState(() {
                              _searchCtrl.clear();
                              _tabIndex = 0;
                            });
                          },
                        );
                      }

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final twoCol = constraints.maxWidth >= 600;
                          if (!twoCol) {
                            return Column(
                              children: [
                                for (var i = 0; i < filtered.length; i++) ...[
                                  BarangCard(
                                    item: filtered[i],
                                    onTap: () => showItemDetailSheet(
                                      context,
                                      ref,
                                      filtered[i],
                                    ),
                                  ),
                                  if (i < filtered.length - 1)
                                    const SizedBox(height: AppSpace.md),
                                ],
                              ],
                            );
                          }
                          final cardWidth =
                              (constraints.maxWidth - AppSpace.md) / 2;
                          return Wrap(
                            spacing: AppSpace.md,
                            runSpacing: AppSpace.md,
                            children: [
                              for (final item in filtered)
                                SizedBox(
                                  width: cardWidth,
                                  child: BarangCard(
                                    item: item,
                                    onTap: () => showItemDetailSheet(
                                      context,
                                      ref,
                                      item,
                                    ),
                                  ),
                                ),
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
        ),
        Positioned(
          left: AppSpace.xl,
          right: AppSpace.xl,
          bottom: MediaQuery.paddingOf(context).bottom + 98,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: PrimaryPillButton(
                label: 'Tambah Barang',
                icon: AppIconKind.plus,
                onPressed: () => showItemFormSheet(context, ref),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
