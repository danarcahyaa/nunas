import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_icon.dart';
import '../data/inventory_repository.dart';

/// Shows the bottom sheet for creating or editing an inventory item (DESIGN.md 6.12, 8.B).
Future<bool?> showItemFormSheet(
  BuildContext context,
  WidgetRef ref, {
  Item? existing,
  String? initialBarcode,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ItemFormSheet(
      ref: ref,
      existing: existing,
      initialBarcode: initialBarcode,
    ),
  );
}

class _ItemFormSheet extends StatefulWidget {
  final WidgetRef ref;
  final Item? existing;
  final String? initialBarcode;

  const _ItemFormSheet({required this.ref, this.existing, this.initialBarcode});

  @override
  State<_ItemFormSheet> createState() => _ItemFormSheetState();
}

class _ItemFormSheetState extends State<_ItemFormSheet> {
  static const _commonUnits = ['pcs', 'kg', 'dus', 'bungkus', 'botol'];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _unitCtrl;
  late final TextEditingController _sellCtrl;
  late final TextEditingController _minCtrl;
  late final TextEditingController _initialStockCtrl;
  late final TextEditingController _initialCostCtrl;
  late final TextEditingController _barcodeCtrl;

  String? _errorMessage;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _nameCtrl = TextEditingController(text: item?.name ?? '');
    _unitCtrl = TextEditingController(text: item?.unit ?? 'pcs');
    _sellCtrl = TextEditingController(text: item != null ? '${item.sell}' : '');
    _minCtrl = TextEditingController(
      text: item != null ? '${item.minStock}' : '5',
    );
    _initialStockCtrl = TextEditingController();
    _initialCostCtrl = TextEditingController();
    _barcodeCtrl = TextEditingController(
      text: item?.barcode ?? widget.initialBarcode ?? '',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _unitCtrl.dispose();
    _sellCtrl.dispose();
    _minCtrl.dispose();
    _initialStockCtrl.dispose();
    _initialCostCtrl.dispose();
    _barcodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    final code = await context.push<String>('/scan');
    if (code != null && mounted) {
      setState(() => _barcodeCtrl.text = code);
    }
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final unit = _unitCtrl.text.trim();
    final sell = int.tryParse(_sellCtrl.text.trim());
    final minStock = int.tryParse(_minCtrl.text.trim()) ?? 0;
    final initialStock = int.tryParse(_initialStockCtrl.text.trim());
    final initialCost = int.tryParse(_initialCostCtrl.text.trim());
    final barcodeRaw = _barcodeCtrl.text.trim();
    final barcode = barcodeRaw.isEmpty ? null : barcodeRaw;

    if (name.isEmpty || unit.isEmpty || sell == null || sell < 0) {
      setState(() {
        _errorMessage =
            'Nama barang, satuan, dan harga jual wajib diisi valid.';
      });
      return;
    }
    if (widget.existing == null) {
      if (initialStock == null || initialStock <= 0) {
        setState(() {
          _errorMessage = 'Stok awal wajib diisi lebih dari 0.';
        });
        return;
      }
      if (initialCost == null || initialCost < 0) {
        setState(() {
          _errorMessage = 'Isi harga beli / modal untuk stok awal.';
        });
        return;
      }
    }

    setState(() {
      _errorMessage = null;
      _saving = true;
    });

    try {
      if (widget.existing == null) {
        await addItem(
          name,
          unit,
          sell,
          minStock < 0 ? 0 : minStock,
          barcode,
          initialStock: initialStock!,
          initialCost: initialCost!,
        );
      } else {
        await updateItem(
          widget.existing!.id,
          name,
          unit,
          sell,
          minStock < 0 ? 0 : minStock,
          barcode,
        );
      }
      widget.ref.invalidate(itemsProvider);
      if (mounted) {
        Navigator.pop(context, true);
        showAppToast(
          context,
          widget.existing == null
              ? 'Barang berhasil ditambahkan'
              : 'Perubahan barang tersimpan',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorMessage = 'Gagal menyimpan barang: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.md,
        AppSpace.xl,
        AppSpace.xl + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.stroke,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Text(
              isEdit ? 'Edit Barang' : 'Tambah Barang Baru',
              style: AppTypography.screenTitle,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              isEdit
                  ? 'Perbarui harga jual, satuan, atau batas stok minimum.'
                  : 'Masukkan detail barang yang akan dijual atau dikelola stoknya.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpace.lg),
            if (_errorMessage != null) ...[
              InlineWarningBanner(message: _errorMessage!),
              const SizedBox(height: AppSpace.md),
            ],
            TextField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Nama barang'),
            ),
            const SizedBox(height: AppSpace.md),
            TextField(
              controller: _unitCtrl,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Satuan (pcs, kg, dus)',
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final unit in _commonUnits)
                  ChoiceChip(
                    label: Text(unit),
                    selected: _unitCtrl.text.trim().toLowerCase() == unit,
                    selectedColor: AppColors.sage,
                    backgroundColor: AppColors.surfaceRaised,
                    side: BorderSide(
                      color: _unitCtrl.text.trim().toLowerCase() == unit
                          ? AppColors.sage
                          : AppColors.stroke,
                    ),
                    labelStyle: AppTypography.caption.copyWith(
                      color: _unitCtrl.text.trim().toLowerCase() == unit
                          ? AppColors.onSage
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    onSelected: (_) => setState(() => _unitCtrl.text = unit),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _sellCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Harga jual (Rp)',
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: TextField(
                    controller: _minCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Stok minimum',
                    ),
                  ),
                ),
              ],
            ),
            if (!isEdit) ...[
              const SizedBox(height: AppSpace.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _initialStockCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Stok awal',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: TextField(
                      controller: _initialCostCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Harga beli / modal (Rp)',
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpace.md),
            TextField(
              controller: _barcodeCtrl,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Barcode (opsional)',
                suffixIcon: Tooltip(
                  message: 'Pindai barcode barang',
                  child: IconButton(
                    onPressed: _scanBarcode,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: const AppIcon(AppIconKind.scan, size: 22),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            PrimaryPillButton(
              label: isEdit ? 'Simpan Perubahan' : 'Tambah Barang',
              loading: _saving,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpace.sm),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: TextButton(
                onPressed: _saving ? null : () => Navigator.pop(context, false),
                child: Text(
                  'Batal',
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows item details and actions (Restock, Edit, Delete) in a bottom sheet.
Future<void> showItemDetailSheet(
  BuildContext context,
  WidgetRef ref,
  Item item,
) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetCtx) =>
        _ItemDetailSheet(parentContext: context, ref: ref, item: item),
  );
}

class _ItemDetailSheet extends StatefulWidget {
  final BuildContext parentContext;
  final WidgetRef ref;
  final Item item;

  const _ItemDetailSheet({
    required this.parentContext,
    required this.ref,
    required this.item,
  });

  @override
  State<_ItemDetailSheet> createState() => _ItemDetailSheetState();
}

class _ItemDetailSheetState extends State<_ItemDetailSheet> {
  bool _confirmDelete = false;
  bool _deleting = false;
  String? _error;

  Future<void> _delete() async {
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await deleteItem(widget.item.id);
      widget.ref.invalidate(itemsProvider);
      if (mounted) {
        Navigator.pop(context);
        if (widget.parentContext.mounted) {
          showAppToast(
            widget.parentContext,
            'Barang "${widget.item.name}" dihapus',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _deleting = false;
          _error = 'Gagal menghapus barang: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final statusBg = item.low ? AppColors.dangerSoft : AppColors.surfaceRaised;
    final statusTextColor = item.low
        ? AppColors.danger
        : AppColors.textSecondary;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.md,
        AppSpace.xl,
        AppSpace.xl + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.stroke,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(AppRadius.badge),
                ),
                child: const Center(child: AppIcon(AppIconKind.box, size: 22)),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: AppTypography.screenTitle),
                    const SizedBox(height: 2),
                    Text(
                      item.barcode != null && item.barcode!.isNotEmpty
                          ? 'Satuan ${item.unit} · Barcode ${item.barcode}'
                          : 'Satuan ${item.unit}',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Container(
            padding: const EdgeInsets.all(AppSpace.lg),
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.stroke),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _DetailMetric(
                    label: 'Stok tersedia',
                    value: '${item.stock} ${item.unit}',
                    badge: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.sm,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.low) ...[
                            const AppIcon(
                              AppIconKind.warning,
                              size: 12,
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            item.low
                                ? 'Di bawah min. (${item.minStock})'
                                : 'Aman',
                            style: AppTypography.badge.copyWith(
                              color: statusTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: _DetailMetric(
                    label: 'Harga jual',
                    value: formatRp(item.sell),
                    subValue: 'HPP ${formatRp(item.cost)}',
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpace.md),
            InlineWarningBanner(message: _error!),
          ],
          const SizedBox(height: AppSpace.xl),
          if (_confirmDelete) ...[
            InlineWarningBanner(
              message:
                  'Hapus "${item.name}"? Riwayat pembelian dan penjualan barang ini juga akan terhapus.',
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                Expanded(
                  child: SecondaryPillButton(
                    label: 'Batal',
                    onPressed: _deleting
                        ? null
                        : () => setState(() => _confirmDelete = false),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: SecondaryPillButton(
                    label: _deleting ? 'Menghapus...' : 'Ya, Hapus',
                    icon: AppIconKind.trash,
                    destructive: true,
                    onPressed: _deleting ? null : _delete,
                  ),
                ),
              ],
            ),
          ] else ...[
            PrimaryPillButton(
              label: 'Restock Barang',
              icon: AppIconKind.restock,
              onPressed: () {
                Navigator.pop(context);
                widget.parentContext.push('/restock?id=${item.id}');
              },
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                Expanded(
                  child: SecondaryPillButton(
                    label: 'Edit',
                    icon: AppIconKind.edit,
                    onPressed: () {
                      Navigator.pop(context);
                      showItemFormSheet(
                        widget.parentContext,
                        widget.ref,
                        existing: item,
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: SecondaryPillButton(
                    label: 'Hapus',
                    icon: AppIconKind.trash,
                    destructive: true,
                    onPressed: () => setState(() => _confirmDelete = true),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailMetric extends StatelessWidget {
  final String label;
  final String value;
  final String? subValue;
  final Widget? badge;

  const _DetailMetric({
    required this.label,
    required this.value,
    this.subValue,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.numeric.copyWith(fontSize: 17)),
        if (subValue != null) ...[
          const SizedBox(height: 4),
          Text(subValue!, style: AppTypography.caption),
        ],
        if (badge != null) ...[const SizedBox(height: 6), badge!],
      ],
    );
  }
}

/// Bottom sheet shown when a scanned barcode does not match any item (DESIGN.md 8.F).
Future<void> showUnknownBarcodeSheet(
  BuildContext context,
  WidgetRef ref,
  String barcode,
) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (sheetCtx) => Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.md,
        AppSpace.xl,
        AppSpace.xl + MediaQuery.paddingOf(sheetCtx).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.stroke,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          const Text(
            'Barang belum terdaftar',
            style: AppTypography.screenTitle,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            'Barcode "$barcode" belum ditemukan di daftar barang toko.',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpace.xl),
          PrimaryPillButton(
            label: 'Tambah Barang',
            icon: AppIconKind.plus,
            onPressed: () {
              Navigator.pop(sheetCtx);
              showItemFormSheet(context, ref, initialBarcode: barcode);
            },
          ),
          const SizedBox(height: AppSpace.sm),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: TextButton(
              onPressed: () => Navigator.pop(sheetCtx),
              child: Text(
                'Tutup',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
