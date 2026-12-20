import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';

Future<String?> showManualBarcodeSheet(BuildContext context) async {
  final codeCtrl = TextEditingController();
  final result = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetCtx) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetCtx).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.md,
          AppSpace.xl,
          AppSpace.xl + bottomInset,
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
            const Text('Input Barcode Manual', style: AppTypography.screenTitle),
            const SizedBox(height: AppSpace.xs),
            const Text(
              'Ketik kode angka atau huruf yang tertera di bawah barcode.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpace.lg),
            TextField(
              controller: codeCtrl,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (v) {
                final trimmed = v.trim();
                if (trimmed.isNotEmpty) Navigator.pop(sheetCtx, trimmed);
              },
              decoration: const InputDecoration(labelText: 'Kode barcode'),
            ),
            const SizedBox(height: AppSpace.xl),
            PrimaryPillButton(
              label: 'Gunakan Barcode',
              onPressed: () {
                final trimmed = codeCtrl.text.trim();
                if (trimmed.isNotEmpty) Navigator.pop(sheetCtx, trimmed);
              },
            ),
          ],
        ),
      );
    },
  );
  codeCtrl.dispose();
  return result;
}
