import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class DateChip extends StatelessWidget {
  final String dayLabel;
  final String dateNumber;
  final bool selected;
  final VoidCallback onTap;

  const DateChip({
    super.key,
    required this.dayLabel,
    required this.dateNumber,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$dayLabel tanggal $dateNumber',
      child: Material(
        color: selected ? AppColors.terracotta : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            constraints: const BoxConstraints(minWidth: 50, minHeight: 64),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: selected ? AppColors.terracotta : AppColors.stroke,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dayLabel,
                  style: AppTypography.caption.copyWith(
                    color: selected ? AppColors.onCta : AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateNumber,
                  style: AppTypography.numeric.copyWith(
                    fontSize: 16,
                    color: selected ? AppColors.onCta : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
