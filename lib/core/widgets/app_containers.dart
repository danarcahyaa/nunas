import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'app_buttons.dart';
import 'app_icon.dart';

/// Responsive width wrapper (phone full width, tablet 720px, desktop 1040px).
class ResponsiveBody extends StatelessWidget {
  final Widget child;
  final double desktopMaxWidth;

  const ResponsiveBody({
    super.key,
    required this.child,
    this.desktopMaxWidth = 1040,
  });

  static bool isTablet(double width) => width >= 600 && width < 960;
  static bool isDesktop(double width) => width >= 960;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final maxW = isDesktop(w)
            ? desktopMaxWidth
            : (isTablet(w) ? 720.0 : double.infinity);
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: child,
          ),
        );
      },
    );
  }
}

/// Top editorial header bar (DESIGN.md 6.1).
class EditorialHeader extends StatelessWidget {
  final String? accountEmail;
  final int lowStockCount;
  final int todayTxCount;
  final VoidCallback onBellTap;
  final VoidCallback? onTxBadgeTap;
  final VoidCallback? onAccountTap;

  const EditorialHeader({
    super.key,
    this.accountEmail,
    required this.lowStockCount,
    required this.todayTxCount,
    required this.onBellTap,
    this.onTxBadgeTap,
    this.onAccountTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayTitle = (accountEmail != null && accountEmail!.isNotEmpty)
        ? accountEmail!
        : 'Toko Anda (Nunas)';
    final avatarInitial = (accountEmail != null && accountEmail!.isNotEmpty)
        ? accountEmail![0].toUpperCase()
        : 'N';

    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: onAccountTap != null,
            label: 'Akun $displayTitle',
            child: Tooltip(
              message: onAccountTap != null ? 'Akun dan keluar' : displayTitle,
              child: InkWell(
                onTap: onAccountTap,
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      ScallopAvatar(initial: avatarInitial, size: 48),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Selamat datang',
                              style: AppTypography.greetingMuted,
                            ),
                            Text(
                              displayTitle,
                              style: AppTypography.greetingName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Semantics(
          button: true,
          label: lowStockCount > 0
              ? 'Peringatan stok rendah, $lowStockCount barang'
              : 'Notifikasi stok aman',
          child: Tooltip(
            message: lowStockCount > 0
                ? '$lowStockCount barang stok rendah'
                : 'Stok dalam batas aman',
            child: InkWell(
              onTap: onBellTap,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const AppIcon(AppIconKind.bell, size: 24),
                    if (lowStockCount > 0)
                      Positioned(
                        top: 10,
                        right: 11,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.canvas,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpace.xs),
        Semantics(
          button: onTxBadgeTap != null,
          label: '$todayTxCount transaksi hari ini',
          child: InkWell(
            onTap: onTxBadgeTap,
            borderRadius: BorderRadius.circular(AppRadius.badge),
            child: Container(
              height: 40,
              constraints: const BoxConstraints(minWidth: 48),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(AppRadius.badge),
                border: Border.all(color: AppColors.stroke),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(
                    AppIconKind.cashier,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$todayTxCount',
                    style: AppTypography.numeric.copyWith(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Inner screen header with circular back button, serif title, and optional trailing action.
class InnerScreenHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  const InnerScreenHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onBack != null)
          CircleIconButton(
            icon: AppIconKind.back,
            tooltip: 'Kembali',
            onTap: onBack!,
          )
        else
          const SizedBox(width: 48),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.screenTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailing != null) trailing! else const SizedBox(width: 48),
      ],
    );
  }
}

/// Primary Sage Hero Card (DESIGN.md 6.2).
class HeroSageCard extends StatelessWidget {
  final List<InlineSpan> headlineSpans;
  final String description;
  final String? ctaLabel;
  final VoidCallback? onCtaTap;
  final bool showIllustration;
  final Widget? bottomMetric;

  const HeroSageCard({
    super.key,
    required this.headlineSpans,
    required this.description,
    this.ctaLabel,
    this.onCtaTap,
    this.showIllustration = true,
    this.bottomMetric,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.sage,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: AppTypography.heroHeadline,
                    children: headlineSpans,
                  ),
                ),
              ),
              if (showIllustration) ...[
                const SizedBox(width: AppSpace.md),
                const SunBoxIllustration(size: 76),
              ],
            ],
          ),
          if (bottomMetric != null) ...[
            const SizedBox(height: AppSpace.md),
            bottomMetric!,
          ],
          const SizedBox(height: AppSpace.sm),
          Text(
            description,
            style: AppTypography.body.copyWith(
              color: AppColors.onSage.withValues(alpha: 0.9),
            ),
          ),
          if (ctaLabel != null && onCtaTap != null) ...[
            const SizedBox(height: AppSpace.xl),
            PrimaryPillButton(label: ctaLabel!, onPressed: onCtaTap),
          ],
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppTypography.sectionTitle)),
        if (actionLabel != null && onActionTap != null)
          InkWell(
            onTap: onActionTap,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionLabel!,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const AppIcon(AppIconKind.chevronRight, size: 16),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class QuickActionTile extends StatelessWidget {
  final AppIconKind icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  const QuickActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: active ? AppColors.surfaceRaised : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            constraints: const BoxConstraints(minWidth: 78, minHeight: 86),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.md,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: active ? AppColors.textPrimary : AppColors.stroke,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIcon(
                  icon,
                  size: 26,
                  color: active ? AppColors.textPrimary : AppColors.textSecondary,
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color:
                        active ? AppColors.textPrimary : AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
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

/// Two-option Segmented Tabs (DESIGN.md 6.6).
class SegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selectedIndex,
                label: labels[i],
                child: InkWell(
                  onTap: () => onChanged(i),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    constraints: const BoxConstraints(minHeight: 44),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.md,
                    ),
                    decoration: BoxDecoration(
                      color: i == selectedIndex
                          ? AppColors.sage
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sectionTitle.copyWith(
                        fontSize: 15,
                        color: i == selectedIndex
                            ? AppColors.onSage
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
