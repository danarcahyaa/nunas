import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_icon.dart';
import '../../inventory/data/inventory_repository.dart';

class LowStockPreviewCard extends StatelessWidget {
  final Item item;
  final VoidCallback onTap;
  final VoidCallback onRestock;

  const LowStockPreviewCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onRestock,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.stroke),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 380 ||
                  MediaQuery.textScalerOf(context).scale(14) > 16;
              final headerRow = Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.dangerSoft,
                      borderRadius: BorderRadius.circular(AppRadius.badge),
                    ),
                    child: const Center(
                      child: AppIcon(
                        AppIconKind.warning,
                        size: 20,
                        color: AppColors.danger,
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
                          'Sisa ${item.stock} ${item.unit} · Min. ${item.minStock} ${item.unit}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: AppSpace.sm),
                    SecondaryPillButton(
                      label: 'Restock',
                      onPressed: onRestock,
                    ),
                  ],
                ],
              );
              if (!compact) return headerRow;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  headerRow,
                  const SizedBox(height: AppSpace.md),
                  SecondaryPillButton(
                    label: 'Restock',
                    onPressed: onRestock,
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
