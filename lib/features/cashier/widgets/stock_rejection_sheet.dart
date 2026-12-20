import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_icon.dart';
import '../../inventory/data/inventory_repository.dart';

/// Rejection bottom sheet when scanned or submitted stock is insufficient (DESIGN.md 8.D).
Future<void> showStockRejectionSheet(BuildContext context, Item item) {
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
          const Row(
            children: [
              AppIcon(AppIconKind.warning, size: 24, color: AppColors.danger),
              SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  'Stok tidak mencukupi',
                  style: AppTypography.screenTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            'Stok "${item.name}" tersisa ${item.stock} ${item.unit}. Kurangi jumlah atau lakukan restock terlebih dahulu.',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpace.xl),
          PrimaryPillButton(
            label: 'Mengerti',
            onPressed: () => Navigator.pop(sheetCtx),
          ),
        ],
      ),
    ),
  );
}
