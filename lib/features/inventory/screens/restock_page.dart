import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_containers.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_icon.dart';
import '../../reports/data/report_repository.dart';
import '../data/inventory_repository.dart';
import '../logic/inventory_logic.dart';
import '../widgets/item_sheets.dart';

class RestockPage extends ConsumerStatefulWidget {
  final String? initialItemId;

  const RestockPage({super.key, this.initialItemId});

  @override
  ConsumerState<RestockPage> createState() => _RestockPageState();
}

class _RestockPageState extends ConsumerState<RestockPage> {
  String? _selectedId;
  final _qtyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool _submitting = false;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialItemId;
  }

  @override
  void didUpdateWidget(covariant RestockPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialItemId != null &&
        widget.initialItemId != oldWidget.initialItemId) {
      _selectedId = widget.initialItemId;
    }
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanItem() async {
    final code = await context.push<String>('/scan');
    if (code == null || !mounted) return;
    final items = ref.read(itemsProvider).value ?? [];
    final match = items.where((i) => i.barcode == code);
    if (match.isEmpty) {
      await showUnknownBarcodeSheet(context, ref, code);
    } else {
      setState(() {
        _selectedId = match.first.id;
        _inlineError = null;
      });
    }
  }

  Future<void> _submit(Item? selected) async {
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    final unitCost = int.tryParse(_priceCtrl.text.trim()) ?? 0;
    if (selected == null) {
      setState(() => _inlineError = 'Pilih barang yang akan di-restock.');
      return;
    }
    if (qty <= 0 || unitCost <= 0) {
      setState(() {
        _inlineError = 'Jumlah beli dan harga beli harus lebih dari 0.';
      });
      return;
    }

    setState(() {
      _inlineError = null;
      _submitting = true;
    });

    try {
      await buy(selected.id, qty, unitCost);
      ref.invalidate(itemsProvider);
      ref.invalidate(reportProvider);
      if (!mounted) return;
      _qtyCtrl.clear();
      _priceCtrl.clear();
      setState(() => _submitting = false);
      showAppToast(context, 'Restock "${selected.name}" tersimpan');
      if (context.canPop()) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _inlineError = 'Gagal menyimpan restock: $e';
        });
      }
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
        desktopMaxWidth: 760,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InnerScreenHeader(
              title: 'Pembelian & Restock',
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/barang'),
              trailing: CircleIconButton(
                icon: AppIconKind.scan,
                tooltip: 'Scan barcode barang',
                onTap: _scanItem,
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            itemsAsync.when(
              loading: () => const SkeletonList(count: 3),
              error: (e, _) => ErrorStateView(
                message: '$e',
                onRetry: () => ref.invalidate(itemsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return EmptyStateView(
                    title: 'Belum ada barang',
                    subtitle:
                        'Tambahkan barang terlebih dahulu sebelum mencatat pembelian stok.',
                    actionLabel: 'Tambah Barang',
                    onAction: () => showItemFormSheet(context, ref),
                  );
                }

                final selected = items.any((i) => i.id == _selectedId)
                    ? items.firstWhere((i) => i.id == _selectedId)
                    : null;
                final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
                final unitCost = int.tryParse(_priceCtrl.text.trim()) ?? 0;
                final canPreview = selected != null && qty > 0 && unitCost > 0;
                final projectedCost = canPreview
                    ? newCost(selected.stock, selected.cost, qty, unitCost)
                    : (selected?.cost ?? 0);
                final projectedStock =
                    (selected?.stock ?? 0) + (qty > 0 ? qty : 0);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_inlineError != null) ...[
                      InlineWarningBanner(message: _inlineError!),
                      const SizedBox(height: AppSpace.md),
                    ],
                    DropdownButtonFormField<String>(
                      initialValue: selected?.id,
                      isExpanded: true,
                      dropdownColor: AppColors.surfaceRaised,
                      decoration: const InputDecoration(
                        labelText: 'Pilih barang',
                      ),
                      items: [
                        for (final item in items)
                          DropdownMenuItem(
                            value: item.id,
                            child: Text(
                              '${item.name} (${item.stock} ${item.unit})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() {
                        _selectedId = v;
                        _inlineError = null;
                      }),
                    ),
                    const SizedBox(height: AppSpace.md),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final sideBySide = constraints.maxWidth >= 520;
                        final qtyField = TextField(
                          controller: _qtyCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (_) => setState(() => _inlineError = null),
                          decoration: InputDecoration(
                            labelText: selected == null
                                ? 'Jumlah beli'
                                : 'Jumlah beli (${selected.unit})',
                          ),
                        );
                        final priceField = TextField(
                          controller: _priceCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (_) => setState(() => _inlineError = null),
                          decoration: const InputDecoration(
                            labelText: 'Harga beli per satuan (Rp)',
                          ),
                        );
                        if (sideBySide) {
                          return Row(
                            children: [
                              Expanded(child: qtyField),
                              const SizedBox(width: AppSpace.md),
                              Expanded(child: priceField),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            qtyField,
                            const SizedBox(height: AppSpace.md),
                            priceField,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: AppSpace.xl),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpace.xl),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: AppColors.stroke),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pratinjau Harga Pokok Baru',
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            selected == null
                                ? 'Pilih barang dan isi jumlah serta harga beli untuk melihat simulasi.'
                                : 'Rata-rata tertimbang otomatis dibulatkan ke rupiah terdekat.',
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppSpace.lg),
                          Row(
                            children: [
                              Expanded(
                                child: _PreviewCol(
                                  label: 'Stok lama',
                                  value: selected == null
                                      ? '-'
                                      : '${selected.stock} ${selected.unit}',
                                ),
                              ),
                              Expanded(
                                child: _PreviewCol(
                                  label: 'Stok sesudah',
                                  value: selected == null
                                      ? '-'
                                      : '$projectedStock ${selected.unit}',
                                ),
                              ),
                              Expanded(
                                child: _PreviewCol(
                                  label: 'HPP lama',
                                  value: selected == null
                                      ? '-'
                                      : formatRp(selected.cost),
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: AppSpace.md),
                            child: Divider(height: 1, color: AppColors.stroke),
                          ),
                          const Text(
                            'Harga Pokok Baru',
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppSpace.xs),
                          CountUpRupiah(
                            amount: projectedCost,
                            style: AppTypography.metricLarge.copyWith(
                              color: canPreview
                                  ? AppColors.terracotta
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.xxl),
                    PrimaryPillButton(
                      label: 'Simpan Restock',
                      icon: AppIconKind.restock,
                      loading: _submitting,
                      onPressed: (selected != null && qty > 0 && unitCost > 0)
                          ? () => _submit(selected)
                          : null,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewCol extends StatelessWidget {
  final String label;
  final String value;

  const _PreviewCol({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.numeric,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
