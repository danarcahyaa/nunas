import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_icon.dart';
import '../widgets/manual_barcode_sheet.dart';
import '../widgets/scanner_overlay_painter.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _scannerCtrl = MobileScannerController();
  late final AnimationController _lineCtrl;
  bool _done = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    _lineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _lineCtrl.dispose();
    _scannerCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleTorch() async {
    await _scannerCtrl.toggleTorch();
    if (mounted) {
      setState(() => _torchOn = !_torchOn);
    }
  }

  Future<void> _openManualInput() async {
    final result = await showManualBarcodeSheet(context);
    if (result != null && result.isNotEmpty && mounted && !_done) {
      _done = true;
      context.pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _scannerCtrl,
            onDetect: (cap) {
              final v = cap.barcodes.firstOrNull?.rawValue;
              if (v != null && !_done) {
                _done = true;
                HapticFeedback.mediumImpact();
                context.pop(v);
              }
            },
          ),
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _lineCtrl,
              builder: (context, _) {
                return CustomPaint(
                  painter: ScannerOverlayPainter(
                    scanProgress: disableAnim ? 0.5 : _lineCtrl.value,
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.xl,
                vertical: AppSpace.xl,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.xl),
                    child: Text.rich(
                      TextSpan(
                        style: AppTypography.heroHeadline.copyWith(fontSize: 24),
                        children: const [
                          TextSpan(text: 'Arahkan ke '),
                          TextSpan(
                            text: 'barcode',
                            style: AppTypography.heroHeadlineItalic,
                          ),
                          TextSpan(text: ' barang'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.md,
                      vertical: AppSpace.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.stroke),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleIconButton(
                          icon: AppIconKind.torch,
                          tooltip: _torchOn ? 'Matikan senter' : 'Nyalakan senter',
                          backgroundColor: _torchOn
                              ? AppColors.terracotta
                              : AppColors.surfaceRaised,
                          iconColor: _torchOn
                              ? AppColors.onCta
                              : AppColors.textPrimary,
                          onTap: _toggleTorch,
                        ),
                        const SizedBox(width: AppSpace.md),
                        SecondaryPillButton(
                          label: 'Input manual',
                          icon: AppIconKind.edit,
                          onPressed: _openManualInput,
                        ),
                        const SizedBox(width: AppSpace.md),
                        CircleIconButton(
                          icon: AppIconKind.close,
                          tooltip: 'Tutup pemindai',
                          onTap: () => context.pop(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
