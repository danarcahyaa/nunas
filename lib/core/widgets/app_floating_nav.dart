import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';

/// Floating bottom navigation capsule (DESIGN.md 6.11).
class AppFloatingNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const AppFloatingNav({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  static const _items = [
    (label: 'Beranda', icon: AppIconKind.home),
    (label: 'Barang', icon: AppIconKind.box),
    (label: 'Kasir', icon: AppIconKind.cashier),
    (label: 'Laporan', icon: AppIconKind.report),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.lg,
        0,
        AppSpace.lg,
        bottomInset + AppSpace.lg,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
              border: Border.all(color: AppColors.stroke),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x59000000), // #000 @ 35%
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: _NavTabItem(
                      label: _items[i].label,
                      icon: _items[i].icon,
                      selected: i == selectedIndex,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onSelect(i);
                      },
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

class _NavTabItem extends StatelessWidget {
  final String label;
  final AppIconKind icon;
  final bool selected;
  final VoidCallback onTap;

  const _NavTabItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: SizedBox(
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  width: selected ? 42 : 36,
                  height: selected ? 42 : 28,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.terracotta : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: AppIcon(
                      icon,
                      size: 21,
                      color: selected ? AppColors.onCta : AppColors.textSecondary,
                    ),
                  ),
                ),
                if (!selected)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      label,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
