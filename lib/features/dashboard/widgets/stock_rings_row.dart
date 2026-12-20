import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../inventory/widgets/progress_ring_card.dart';

class StockRingsRow extends StatelessWidget {
  final int total;
  final int safeCount;
  final int lowCount;
  final int nearMinCount;
  final VoidCallback onOpenAll;
  final VoidCallback onOpenLow;

  const StockRingsRow({
    super.key,
    required this.total,
    required this.safeCount,
    required this.lowCount,
    required this.nearMinCount,
    required this.onOpenAll,
    required this.onOpenLow,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ProgressRingCard(
            count: safeCount,
            total: total,
            unitLabel: 'SKU',
            title: 'Stok aman',
            ringColor: AppColors.terracotta,
            onTap: onOpenAll,
          ),
          const SizedBox(width: AppSpace.md),
          ProgressRingCard(
            count: lowCount,
            total: total,
            unitLabel: 'SKU',
            title: 'Di bawah min.',
            ringColor: AppColors.danger,
            onTap: onOpenLow,
          ),
          const SizedBox(width: AppSpace.md),
          ProgressRingCard(
            count: nearMinCount,
            total: total,
            unitLabel: 'SKU',
            title: 'Hampir habis',
            ringColor: AppColors.sun,
            onTap: onOpenAll,
          ),
        ],
      ),
    );
  }
}
