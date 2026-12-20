import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';

class PrimaryPillButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final AppIconKind? icon;

  const PrimaryPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  @override
  State<PrimaryPillButton> createState() => _PrimaryPillButtonState();
}

class _PrimaryPillButtonState extends State<PrimaryPillButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.loading;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return AnimatedScale(
      scale: (!disableAnim && _pressed && enabled) ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: enabled ? widget.onPressed : null,
          onHover: (_) {},
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.textPrimary,
            foregroundColor: AppColors.onCta,
            disabledBackgroundColor: AppColors.surfaceRaised,
            disabledForegroundColor: AppColors.textDisabled,
            shape: const StadiumBorder(),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
          ),
          child: Listener(
            onPointerDown: (_) => setState(() => _pressed = true),
            onPointerUp: (_) => setState(() => _pressed = false),
            onPointerCancel: (_) => setState(() => _pressed = false),
            child: widget.loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.onCta,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        AppIcon(
                          widget.icon!,
                          size: 18,
                          color: enabled ? AppColors.onCta : AppColors.textDisabled,
                        ),
                        const SizedBox(width: AppSpace.sm),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          style: AppTypography.button.copyWith(
                            color: enabled
                                ? AppColors.onCta
                                : AppColors.textDisabled,
                          ),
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

class SecondaryPillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppIconKind? icon;
  final bool destructive;

  const SecondaryPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = destructive ? AppColors.dangerSoft : AppColors.surfaceRaised;
    final fg = destructive ? AppColors.danger : AppColors.textPrimary;
    final border = destructive ? AppColors.dangerBorder : AppColors.stroke;

    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledForegroundColor: AppColors.textDisabled,
          side: BorderSide(color: border),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              AppIcon(icon!, size: 18, color: fg),
              const SizedBox(width: AppSpace.sm),
            ],
            Flexible(
              child: Text(
                label,
                style: AppTypography.button.copyWith(fontSize: 14, color: fg),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  final AppIconKind icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? iconColor;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: backgroundColor ?? AppColors.surfaceRaised,
          shape: const CircleBorder(side: BorderSide(color: AppColors.stroke)),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: AppIcon(
                  icon,
                  size: 20,
                  color: iconColor ?? AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
