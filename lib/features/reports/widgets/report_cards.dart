import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_icon.dart';

class SummaryStatCard extends StatelessWidget {
  final String label;
  final String value;

  const SummaryStatCard({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(height: AppSpace.xs),
          Text(
            value,
            style: AppTypography.metricLarge.copyWith(fontSize: 26),
          ),
        ],
      ),
    );
  }
}

class BreakdownRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const BreakdownRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTypography.body)),
        const SizedBox(width: AppSpace.md),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              style: AppTypography.numeric.copyWith(
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SaleHistoryCard extends StatelessWidget {
  final String name;
  final int qty;
  final int sellPrice;
  final int cost;
  final int profit;
  final String timeLabel;

  const SaleHistoryCard({
    super.key,
    required this.name,
    required this.qty,
    required this.sellPrice,
    required this.cost,
    required this.profit,
    required this.timeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final profitColor = profit > 0
        ? AppColors.success
        : (profit < 0 ? AppColors.danger : AppColors.textSecondary);

    return Container(
      constraints: const BoxConstraints(minHeight: 72),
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
              borderRadius: BorderRadius.circular(AppRadius.badge),
            ),
            child: const Center(
              child: AppIcon(AppIconKind.cashier, size: 20),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$name × $qty',
                  style: AppTypography.itemTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '$timeLabel · Jual ${formatRp(sellPrice)} · HPP ${formatRp(cost)}',
                  style: AppTypography.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Text(
            profit >= 0 ? '+${formatRp(profit)}' : formatRp(profit),
            style: AppTypography.numeric.copyWith(color: profitColor),
          ),
        ],
      ),
    );
  }
}
