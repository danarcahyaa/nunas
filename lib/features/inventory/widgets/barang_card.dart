import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_icon.dart';
import '../data/inventory_repository.dart';

class BarangCard extends StatelessWidget {
  final Item item;
  final VoidCallback onTap;

  const BarangCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isLow = item.low;
    final badgeBg = isLow ? AppColors.dangerSoft : AppColors.surfaceRaised;
    final badgeFg = isLow ? AppColors.danger : AppColors.textSecondary;

    return Semantics(
      button: true,
      label:
          '${item.name}, harga jual ${formatRp(item.sell)}, stok ${item.stock} ${item.unit}, ${isLow ? "stok rendah" : "stok aman"}',
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            constraints: const BoxConstraints(minHeight: 76),
            padding: const EdgeInsets.all(AppSpace.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: isLow ? AppColors.dangerBorder : AppColors.stroke,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.sageSoft,
                    borderRadius: BorderRadius.circular(AppRadius.badge),
                  ),
                  child: const Center(
                    child: AppIcon(AppIconKind.box, size: 20),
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
                      const SizedBox(height: 3),
                      Text(
                        '${item.unit} · Jual ${formatRp(item.sell)} · HPP ${formatRp(item.cost)}',
                        style: AppTypography.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.stock} ${item.unit}',
                      style: AppTypography.numeric.copyWith(
                        color: isLow ? AppColors.danger : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.sm,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isLow) ...[
                            const AppIcon(
                              AppIconKind.warning,
                              size: 12,
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            item.outOfStock
                                ? 'Habis'
                                : (isLow ? 'Stok rendah' : 'Aman'),
                            style: AppTypography.badge.copyWith(color: badgeFg),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
