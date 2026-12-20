import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ScannerOverlayPainter extends CustomPainter {
  final double scanProgress;

  const ScannerOverlayPainter({required this.scanProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final frameSize = (size.shortestSide * 0.68).clamp(200.0, 290.0);
    final frameRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: frameSize,
      height: frameSize,
    );
    final frameRRect = RRect.fromRectAndRadius(
      frameRect,
      const Radius.circular(AppRadius.hero),
    );

    final scrimPath = Path.combine(
      PathOperation.difference,
      Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
      Path()..addRRect(frameRRect),
    );
    canvas.drawPath(scrimPath, Paint()..color = AppColors.scrim);

    const cornerLen = 28.0;
    const r = AppRadius.hero;
    final bracketPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final l = frameRect.left;
    final t = frameRect.top;
    final ri = frameRect.right;
    final b = frameRect.bottom;

    final corners = Path()
      ..moveTo(l, t + cornerLen)
      ..lineTo(l, t + r)
      ..arcToPoint(Offset(l + r, t), radius: const Radius.circular(r))
      ..lineTo(l + cornerLen, t)
      ..moveTo(ri - cornerLen, t)
      ..lineTo(ri - r, t)
      ..arcToPoint(Offset(ri, t + r), radius: const Radius.circular(r))
      ..lineTo(ri, t + cornerLen)
      ..moveTo(ri, b - cornerLen)
      ..lineTo(ri, b - r)
      ..arcToPoint(Offset(ri - r, b), radius: const Radius.circular(r))
      ..lineTo(ri - cornerLen, b)
      ..moveTo(l + cornerLen, b)
      ..lineTo(l + r, b)
      ..arcToPoint(Offset(l, b - r), radius: const Radius.circular(r))
      ..lineTo(l, b - cornerLen);
    canvas.drawPath(corners, bracketPaint);

    final y = frameRect.top + 18 + (frameRect.height - 36) * scanProgress;
    canvas.drawLine(
      Offset(frameRect.left + 16, y),
      Offset(frameRect.right - 16, y),
      Paint()
        ..color = AppColors.sage
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant ScannerOverlayPainter oldDelegate) =>
      oldDelegate.scanProgress != scanProgress;
}
