import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_icon.dart';

String formatRp(num n) {
  final s = n.round().abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${n < 0 ? '-' : ''}Rp$b';
}

void showAppToast(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 2500),
        content: Row(
          children: [
            AppIcon(
              isError ? AppIconKind.warning : AppIconKind.check,
              size: 18,
              color: isError ? AppColors.danger : AppColors.success,
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Text(
                message,
                style: AppTypography.body.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
}

/// Shared bottom clearance so scrollable pages never lose their last items behind AppFloatingNav.
double navBottomClearance(BuildContext context, {double extra = 0}) {
  return MediaQuery.paddingOf(context).bottom + 104 + extra;
}
