import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_containers.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_icon.dart';
import '../../inventory/data/inventory_repository.dart';
import '../../inventory/widgets/item_sheets.dart';
import '../../reports/data/report_repository.dart';
import '../data/cashier_repository.dart';
import '../logic/cashier_logic.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/stock_rejection_sheet.dart';

class KasirPage extends ConsumerStatefulWidget {
  const KasirPage({super.key});

  @override
  ConsumerState<KasirPage> createState() => _KasirPageState();
}

class _KasirPageState extends ConsumerState<KasirPage> {
  final Map<String, int> _cart = {};
  String? _pickerId;
  bool _submitting = false;

  Future<void> _scanToAdd() async {
    final code = await context.push<String>('/scan');
    if (code == null || !mounted) return;
    final items = ref.read(itemsProvider).value ?? [];
    final match = items.where((i) => i.barcode == code);
    if (match.isEmpty) {
      await showUnknownBarcodeSheet(context, ref, code);
      return;
    }
    final item = match.first;
    final nextQty = (_cart[item.id] ?? 0) + 1;
    if (nextQty > item.stock) {
      await showStockRejectionSheet(context, item);
      return;
    }
    setState(() => _cart[item.id] = nextQty);
    showAppToast(context, '${item.name} ditambahkan ke keranjang');
  }

  Future<void> _checkout(List<Item> allItems) async {
    final itemMap = {for (final i in allItems) i.id: i};
    final lines = <({String id, int qty})>[];
    for (final entry in _cart.entries) {
      if (entry.value <= 0) continue;
      final item = itemMap[entry.key];
      if (item == null) continue;
      if (entry.value > item.stock) {
        await showStockRejectionSheet(context, item);
        return;
      }
      lines.add((id: item.id, qty: entry.value));
    }
    if (lines.isEmpty) return;

    setState(() => _submitting = true);
    try {
      await sellCart(lines);
      ref.invalidate(itemsProvider);
      ref.invalidate(reportProvider);
      if (!mounted) return;
      setState(() {
        _cart.clear();
        _pickerId = null;
        _submitting = false;
      });
      showAppToast(context, 'Penjualan berhasil dicatat');
    } on InsufficientStock catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showAppToast(context, 'Ditolak: $e', isError: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showAppToast(context, 'Gagal mencatat penjualan: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(itemsProvider);

    return SingleChildScrollView(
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
              title: 'Kasir Penjualan',
              trailing: CircleIconButton(
                icon: AppIconKind.scan,
                tooltip: 'Scan barcode untuk tambah ke keranjang',
                onTap: _scanToAdd,
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            itemsAsync.when(
              loading: () => const SkeletonList(count: 4),
              error: (e, _) => ErrorStateView(
                message: '$e',
                onRetry: () => ref.invalidate(itemsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return EmptyStateView(
                    title: 'Belum ada barang untuk dijual',
                    subtitle:
                        'Tambahkan barang dan catat stok awal agar kasir bisa digunakan.',
                    actionLabel: 'Tambah Barang',
                    onAction: () => showItemFormSheet(context, ref),
                  );
                }

                final itemMap = {for (final i in items) i.id: i};
                final cartLines = _cart.entries
                    .where((e) => e.value > 0 && itemMap.containsKey(e.key))
                    .map((e) => (item: itemMap[e.key]!, qty: e.value))
                    .toList();

                final insufficient =
                    cartLines.where((l) => l.qty > l.item.stock).toList();
                final totalSell = cartLines.fold<int>(
                  0,
                  (sum, l) => sum + l.item.sell * l.qty,
                );
                final totalProfit = cartLines.fold<int>(
                  0,
                  (sum, l) => sum + saleProfit(l.item.sell, l.item.cost, l.qty),
                );
                final canPay =
                    cartLines.isNotEmpty && insufficient.isEmpty && !_submitting;

                final pickerWidget = Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: items.any((i) => i.id == _pickerId)
                            ? _pickerId
                            : null,
                        isExpanded: true,
                        dropdownColor: AppColors.surfaceRaised,
                        decoration: const InputDecoration(
                          labelText: 'Pilih barang untuk dijual',
                        ),
                        items: [
                          for (final i in items)
                            DropdownMenuItem(
                              value: i.id,
                              child: Text(
                                '${i.name} · ${formatRp(i.sell)} (stok ${i.stock})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.body,
                              ),
                            ),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() {
                            _pickerId = v;
                            _cart[v] = (_cart[v] ?? 0) + 1;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    CircleIconButton(
                      icon: AppIconKind.plus,
                      tooltip: 'Tambah jumlah barang terpilih',
                      onTap: () {
                        final id = _pickerId ?? items.first.id;
                        setState(() {
                          _pickerId = id;
                          _cart[id] = (_cart[id] ?? 0) + 1;
                        });
                      },
                    ),
                  ],
                );

                final cartSection = cartLines.isEmpty
                    ? const EmptyStateView(
                        title: 'Keranjang masih kosong',
                        subtitle:
                            'Pilih barang dari daftar di atas atau tekan ikon scan di kanan atas.',
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < cartLines.length; i++) ...[
                            CartItemCard(
                              item: cartLines[i].item,
                              qty: cartLines[i].qty,
                              onDecrease: () {
                                setState(() {
                                  final next = cartLines[i].qty - 1;
                                  if (next <= 0) {
                                    _cart.remove(cartLines[i].item.id);
                                  } else {
                                    _cart[cartLines[i].item.id] = next;
                                  }
                                });
                              },
                              onIncrease: () {
                                setState(() {
                                  _cart[cartLines[i].item.id] =
                                      cartLines[i].qty + 1;
                                });
                              },
                            ),
                            if (i < cartLines.length - 1)
                              const SizedBox(height: AppSpace.md),
                          ],
                        ],
                      );

                final summarySection = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (insufficient.isNotEmpty) ...[
                      InlineWarningBanner(
                        message: insufficient.length == 1
                            ? 'Stok tidak mencukupi. Tersisa ${insufficient.first.item.stock} item (${insufficient.first.item.name}).'
                            : 'Ada ${insufficient.length} barang yang melebihi stok tersedia.',
                      ),
                      const SizedBox(height: AppSpace.md),
                    ],
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpace.xl),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: AppColors.stroke),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Estimasi Laba Transaksi',
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: AppSpace.md),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Total tagihan',
                                  style: AppTypography.caption,
                                ),
                              ),
                              const SizedBox(width: AppSpace.sm),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    formatRp(totalSell),
                                    style: AppTypography.numeric,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.sm),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Estimasi laba bersih',
                                  style: AppTypography.caption,
                                ),
                              ),
                              const SizedBox(width: AppSpace.sm),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: CountUpRupiah(
                                    amount: totalProfit,
                                    style: AppTypography.numeric.copyWith(
                                      fontSize: 18,
                                      color: totalProfit > 0
                                          ? AppColors.success
                                          : (totalProfit < 0
                                              ? AppColors.danger
                                              : AppColors.textSecondary),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.xl),
                    PrimaryPillButton(
                      label: 'Selesaikan Penjualan',
                      icon: AppIconKind.check,
                      loading: _submitting,
                      onPressed: canPay ? () => _checkout(items) : null,
                    ),
                  ],
                );

                return LayoutBuilder(
                  builder: (context, constraints) {
                    if (ResponsiveBody.isDesktop(constraints.maxWidth)) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Column(
                              children: [
                                pickerWidget,
                                const SizedBox(height: AppSpace.lg),
                                cartSection,
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpace.xl),
                          Expanded(flex: 4, child: summarySection),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        pickerWidget,
                        const SizedBox(height: AppSpace.lg),
                        cartSection,
                        const SizedBox(height: AppSpace.xl),
                        summarySection,
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
