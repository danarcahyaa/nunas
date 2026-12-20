import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_icon.dart';
import '../../inventory/data/inventory_repository.dart';
import '../logic/cashier_logic.dart';

class CartItemCard extends StatelessWidget {
  final Item item;
  final int qty;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const CartItemCard({
    super.key,
    required this.item,
    required this.qty,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final overStock = qty > item.stock;
    final lineProfit = saleProfit(item.sell, item.cost, qty);

    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: overStock ? AppColors.danger : AppColors.stroke,
          width: overStock ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: overStock ? AppColors.dangerSoft : AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(AppRadius.badge),
                ),
                child: Center(
                  child: AppIcon(
                    overStock ? AppIconKind.warning : AppIconKind.cashier,
                    size: 20,
                    color: overStock ? AppColors.danger : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: AppTypography.itemTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatRp(item.sell)} / ${item.unit} · Stok ${item.stock}',
                      style: AppTypography.caption.copyWith(
                        color: overStock
                            ? AppColors.danger
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatRp(item.sell * qty),
                    style: AppTypography.numeric,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Laba ${formatRp(lineProfit)}',
                    style: AppTypography.caption.copyWith(
                      color: lineProfit > 0
                          ? AppColors.success
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CircleIconButton(
                icon: qty <= 1 ? AppIconKind.trash : AppIconKind.minus,
                tooltip: qty <= 1 ? 'Hapus dari keranjang' : 'Kurangi jumlah',
                iconColor: qty <= 1 ? AppColors.danger : AppColors.textPrimary,
                onTap: onDecrease,
              ),
              const SizedBox(width: AppSpace.sm),
              Container(
                constraints: const BoxConstraints(minWidth: 44),
                alignment: Alignment.center,
                child: Text(
                  '$qty',
                  style: AppTypography.numeric.copyWith(fontSize: 17),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              CircleIconButton(
                icon: AppIconKind.plus,
                tooltip: 'Tambah jumlah',
                onTap: onIncrease,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
