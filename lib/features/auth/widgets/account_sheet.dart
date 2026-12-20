import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_icon.dart';
import '../../inventory/data/inventory_repository.dart';
import '../../reports/data/report_repository.dart';
import '../data/auth_repository.dart';

/// Shows the logged-in account sheet with sign-out action.
Future<void> showAccountSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (sheetCtx) => _AccountSheet(
      parentContext: context,
      ref: ref,
    ),
  );
}

class _AccountSheet extends StatefulWidget {
  final BuildContext parentContext;
  final WidgetRef ref;

  const _AccountSheet({required this.parentContext, required this.ref});

  @override
  State<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<_AccountSheet> {
  bool _signingOut = false;
  String? _error;

  Future<void> _signOut() async {
    setState(() {
      _signingOut = true;
      _error = null;
    });
    try {
      await widget.ref.read(authRepositoryProvider).signOut();
      widget.ref.invalidate(itemsProvider);
      widget.ref.invalidate(reportProvider);
      if (mounted) {
        Navigator.pop(context);
      }
      if (widget.parentContext.mounted) {
        showAppToast(widget.parentContext, 'Berhasil keluar dari akun');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _signingOut = false;
          _error = 'Gagal keluar: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.ref.watch(authUserProvider);
    final email = user?.email.isNotEmpty == true ? user!.email : 'Akun aktif';
    final initial = email.isNotEmpty ? email[0].toUpperCase() : 'N';

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.md,
        AppSpace.xl,
        AppSpace.xl + MediaQuery.paddingOf(context).bottom,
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
          Row(
            children: [
              ScallopAvatar(initial: initial, size: 48),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Akun Toko', style: AppTypography.screenTitle),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: AppTypography.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpace.md),
            InlineWarningBanner(message: _error!),
          ],
          const SizedBox(height: AppSpace.xl),
          SizedBox(
            width: double.infinity,
            child: SecondaryPillButton(
              label: _signingOut ? 'Keluar...' : 'Keluar dari Akun',
              icon: AppIconKind.logout,
              destructive: true,
              onPressed: _signingOut ? null : _signOut,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: TextButton(
              onPressed: _signingOut ? null : () => Navigator.pop(context),
              child: Text(
                'Tutup',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
