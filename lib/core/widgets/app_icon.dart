import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum AppIconKind {
  home,
  box,
  restock,
  cashier,
  report,
  scan,
  bell,
  calendar,
  warning,
  search,
  plus,
  minus,
  check,
  close,
  back,
  edit,
  trash,
  torch,
  chevronRight,
  eye,
  eyeOff,
  logout,
}

/// Custom 1.75px rounded line-art icons tailored to store inventory and cashier tasks.
class AppIcon extends StatelessWidget {
  final AppIconKind kind;
  final double size;
  final Color color;

  const AppIcon(
    this.kind, {
    super.key,
    this.size = 24,
    this.color = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AppIconPainter(kind: kind, color: color),
      ),
    );
  }
}

class _AppIconPainter extends CustomPainter {
  final AppIconKind kind;
  final Color color;

  const _AppIconPainter({required this.kind, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Offset p(double x, double y) => Offset(x * s, y * s);

    switch (kind) {
      case AppIconKind.home:
        final path = Path()
          ..moveTo(3 * s, 10.5 * s)
          ..lineTo(12 * s, 3.5 * s)
          ..lineTo(21 * s, 10.5 * s)
          ..moveTo(5.5 * s, 9 * s)
          ..lineTo(5.5 * s, 19.5 * s)
          ..arcToPoint(
            p(7, 21),
            radius: Radius.circular(1.5 * s),
            clockwise: false,
          )
          ..lineTo(17 * s, 21 * s)
          ..arcToPoint(
            p(18.5, 19.5),
            radius: Radius.circular(1.5 * s),
            clockwise: false,
          )
          ..lineTo(18.5 * s, 9 * s);
        canvas.drawPath(path, paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(9.5 * s, 14 * s, 5 * s, 7 * s),
            Radius.circular(1 * s),
          ),
          paint,
        );
      case AppIconKind.box:
        final box = RRect.fromRectAndRadius(
          Rect.fromLTWH(3.5 * s, 5 * s, 17 * s, 14.5 * s),
          Radius.circular(2.5 * s),
        );
        canvas.drawRRect(box, paint);
        canvas.drawLine(p(3.5, 9.5), p(20.5, 9.5), paint);
        canvas.drawLine(p(9.5, 13.5), p(14.5, 13.5), paint);
      case AppIconKind.restock:
        canvas.drawLine(p(12, 3.5), p(12, 13), paint);
        canvas.drawLine(p(8.5, 9.5), p(12, 13), paint);
        canvas.drawLine(p(15.5, 9.5), p(12, 13), paint);
        final tray = Path()
          ..moveTo(4 * s, 14 * s)
          ..lineTo(4 * s, 18.5 * s)
          ..arcToPoint(
            p(6, 20.5),
            radius: Radius.circular(2 * s),
            clockwise: false,
          )
          ..lineTo(18 * s, 20.5 * s)
          ..arcToPoint(
            p(20, 18.5),
            radius: Radius.circular(2 * s),
            clockwise: false,
          )
          ..lineTo(20 * s, 14 * s);
        canvas.drawPath(tray, paint);
      case AppIconKind.cashier:
        final receipt = Path()
          ..moveTo(5.5 * s, 3.5 * s)
          ..lineTo(18.5 * s, 3.5 * s)
          ..lineTo(18.5 * s, 20.5 * s)
          ..lineTo(15.5 * s, 18.5 * s)
          ..lineTo(12 * s, 20.5 * s)
          ..lineTo(8.5 * s, 18.5 * s)
          ..lineTo(5.5 * s, 20.5 * s)
          ..close();
        canvas.drawPath(receipt, paint);
        canvas.drawLine(p(8.5, 8.5), p(15.5, 8.5), paint);
        canvas.drawLine(p(8.5, 12.5), p(13.5, 12.5), paint);
      case AppIconKind.report:
        canvas.drawLine(p(4, 19.5), p(20, 19.5), paint);
        canvas.drawLine(p(6.5, 19.5), p(6.5, 13), paint);
        canvas.drawLine(p(12, 19.5), p(12, 7.5), paint);
        canvas.drawLine(p(17.5, 19.5), p(17.5, 10.5), paint);
      case AppIconKind.scan:
        final tl = Path()
          ..moveTo(4 * s, 8 * s)
          ..lineTo(4 * s, 5.5 * s)
          ..arcToPoint(p(5.5, 4), radius: Radius.circular(1.5 * s))
          ..lineTo(8 * s, 4 * s);
        final tr = Path()
          ..moveTo(16 * s, 4 * s)
          ..lineTo(18.5 * s, 4 * s)
          ..arcToPoint(p(20, 5.5), radius: Radius.circular(1.5 * s))
          ..lineTo(20 * s, 8 * s);
        final bl = Path()
          ..moveTo(4 * s, 16 * s)
          ..lineTo(4 * s, 18.5 * s)
          ..arcToPoint(
            p(5.5, 20),
            radius: Radius.circular(1.5 * s),
            clockwise: false,
          )
          ..lineTo(8 * s, 20 * s);
        final br = Path()
          ..moveTo(16 * s, 20 * s)
          ..lineTo(18.5 * s, 20 * s)
          ..arcToPoint(
            p(20, 18.5),
            radius: Radius.circular(1.5 * s),
            clockwise: false,
          )
          ..lineTo(20 * s, 16 * s);
        canvas.drawPath(tl, paint);
        canvas.drawPath(tr, paint);
        canvas.drawPath(bl, paint);
        canvas.drawPath(br, paint);
        canvas.drawLine(p(5.5, 12), p(18.5, 12), paint);
      case AppIconKind.bell:
        final bell = Path()
          ..moveTo(6.5 * s, 15.5 * s)
          ..lineTo(6.5 * s, 10 * s)
          ..arcToPoint(p(17.5, 10), radius: Radius.circular(5.5 * s))
          ..lineTo(17.5 * s, 15.5 * s)
          ..lineTo(19.5 * s, 17.5 * s)
          ..lineTo(4.5 * s, 17.5 * s)
          ..close();
        canvas.drawPath(bell, paint);
        canvas.drawLine(p(10.5, 20.5), p(13.5, 20.5), paint);
      case AppIconKind.calendar:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(3.5 * s, 5 * s, 17 * s, 15.5 * s),
            Radius.circular(2.5 * s),
          ),
          paint,
        );
        canvas.drawLine(p(3.5, 10), p(20.5, 10), paint);
        canvas.drawLine(p(8, 3.5), p(8, 6.5), paint);
        canvas.drawLine(p(16, 3.5), p(16, 6.5), paint);
      case AppIconKind.warning:
        final tri = Path()
          ..moveTo(12 * s, 4 * s)
          ..lineTo(20.5 * s, 19 * s)
          ..lineTo(3.5 * s, 19 * s)
          ..close();
        canvas.drawPath(tri, paint);
        canvas.drawLine(p(12, 10), p(12, 13.5), paint);
        canvas.drawCircle(
          p(12, 16.5),
          0.75 * s,
          paint..style = PaintingStyle.fill,
        );
      case AppIconKind.search:
        canvas.drawCircle(p(10.5, 10.5), 6 * s, paint);
        canvas.drawLine(p(15, 15), p(20, 20), paint);
      case AppIconKind.plus:
        canvas.drawLine(p(12, 5.5), p(12, 18.5), paint);
        canvas.drawLine(p(5.5, 12), p(18.5, 12), paint);
      case AppIconKind.minus:
        canvas.drawLine(p(5.5, 12), p(18.5, 12), paint);
      case AppIconKind.check:
        final tick = Path()
          ..moveTo(5 * s, 12.5 * s)
          ..lineTo(9.8 * s, 17 * s)
          ..lineTo(19 * s, 7.5 * s);
        canvas.drawPath(tick, paint);
      case AppIconKind.close:
        canvas.drawLine(p(6.5, 6.5), p(17.5, 17.5), paint);
        canvas.drawLine(p(17.5, 6.5), p(6.5, 17.5), paint);
      case AppIconKind.back:
        canvas.drawLine(p(19, 12), p(5.5, 12), paint);
        canvas.drawLine(p(11, 6.5), p(5.5, 12), paint);
        canvas.drawLine(p(11, 17.5), p(5.5, 12), paint);
      case AppIconKind.edit:
        final pen = Path()
          ..moveTo(4.5 * s, 19.5 * s)
          ..lineTo(5.5 * s, 15.5 * s)
          ..lineTo(16.5 * s, 4.5 * s)
          ..lineTo(19.5 * s, 7.5 * s)
          ..lineTo(8.5 * s, 18.5 * s)
          ..close();
        canvas.drawPath(pen, paint);
      case AppIconKind.trash:
        canvas.drawLine(p(4.5, 6.5), p(19.5, 6.5), paint);
        canvas.drawLine(p(9.5, 4), p(14.5, 4), paint);
        final bin = Path()
          ..moveTo(6.5 * s, 6.5 * s)
          ..lineTo(7.5 * s, 19.5 * s)
          ..lineTo(16.5 * s, 19.5 * s)
          ..lineTo(17.5 * s, 6.5 * s);
        canvas.drawPath(bin, paint);
      case AppIconKind.torch:
        final bolt = Path()
          ..moveTo(13 * s, 3.5 * s)
          ..lineTo(6.5 * s, 13 * s)
          ..lineTo(12 * s, 13 * s)
          ..lineTo(11 * s, 20.5 * s)
          ..lineTo(17.5 * s, 11 * s)
          ..lineTo(12 * s, 11 * s)
          ..close();
        canvas.drawPath(bolt, paint);
      case AppIconKind.chevronRight:
        final chev = Path()
          ..moveTo(9 * s, 6 * s)
          ..lineTo(15 * s, 12 * s)
          ..lineTo(9 * s, 18 * s);
        canvas.drawPath(chev, paint);
      case AppIconKind.eye:
        final eyeOutline = Path()
          ..moveTo(2.5 * s, 12 * s)
          ..quadraticBezierTo(12 * s, 4.5 * s, 21.5 * s, 12 * s)
          ..quadraticBezierTo(12 * s, 19.5 * s, 2.5 * s, 12 * s);
        canvas.drawPath(eyeOutline, paint);
        canvas.drawCircle(p(12, 12), 2.8 * s, paint);
      case AppIconKind.eyeOff:
        final eyeOutline = Path()
          ..moveTo(2.5 * s, 12 * s)
          ..quadraticBezierTo(12 * s, 4.5 * s, 21.5 * s, 12 * s)
          ..quadraticBezierTo(12 * s, 19.5 * s, 2.5 * s, 12 * s);
        canvas.drawPath(eyeOutline, paint);
        canvas.drawLine(p(4.5, 4.5), p(19.5, 19.5), paint);
      case AppIconKind.logout:
        final frame = Path()
          ..moveTo(14 * s, 4.5 * s)
          ..lineTo(6.5 * s, 4.5 * s)
          ..arcToPoint(
            p(4.5, 6.5),
            radius: Radius.circular(2 * s),
            clockwise: false,
          )
          ..lineTo(4.5 * s, 17.5 * s)
          ..arcToPoint(
            p(6.5, 19.5),
            radius: Radius.circular(2 * s),
            clockwise: false,
          )
          ..lineTo(14 * s, 19.5 * s);
        canvas.drawPath(frame, paint);
        canvas.drawLine(p(10, 12), p(20, 12), paint);
        canvas.drawLine(p(16.5, 8.5), p(20, 12), paint);
        canvas.drawLine(p(16.5, 15.5), p(20, 12), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AppIconPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}

/// Flat geometric cardboard box illustration in Sun (#F2C94C) with dark outline (DESIGN.md 5).
class SunBoxIllustration extends StatelessWidget {
  final double size;

  const SunBoxIllustration({super.key, this.size = 76});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _SunBoxPainter()),
      ),
    );
  }
}

class _SunBoxPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 80.0;
    final fill = Paint()
      ..color = AppColors.sun
      ..style = PaintingStyle.fill;
    final shade = Paint()
      ..color = const Color(0xFFD4AC32)
      ..style = PaintingStyle.fill;
    final outline = Paint()
      ..color = AppColors.onCta
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * s
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(16 * s, 28 * s, 48 * s, 40 * s),
      Radius.circular(8 * s),
    );
    canvas.drawRRect(body, fill);

    final innerBand = Path()
      ..moveTo(18 * s, 48 * s)
      ..lineTo(62 * s, 48 * s)
      ..lineTo(62 * s, 60 * s)
      ..arcToPoint(Offset(56 * s, 66 * s), radius: Radius.circular(6 * s))
      ..lineTo(24 * s, 66 * s)
      ..arcToPoint(Offset(18 * s, 60 * s), radius: Radius.circular(6 * s))
      ..close();
    canvas.drawPath(innerBand, shade);
    canvas.drawRRect(body, outline);

    final leftFlap = Path()
      ..moveTo(16 * s, 28 * s)
      ..lineTo(8 * s, 16 * s)
      ..lineTo(36 * s, 16 * s)
      ..lineTo(40 * s, 28 * s)
      ..close();
    final rightFlap = Path()
      ..moveTo(40 * s, 28 * s)
      ..lineTo(44 * s, 16 * s)
      ..lineTo(72 * s, 16 * s)
      ..lineTo(64 * s, 28 * s)
      ..close();
    canvas.drawPath(leftFlap, fill);
    canvas.drawPath(leftFlap, outline);
    canvas.drawPath(rightFlap, fill);
    canvas.drawPath(rightFlap, outline);

    final dot = Paint()
      ..color = AppColors.onCta
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(32 * s, 43 * s), 2.3 * s, dot);
    canvas.drawCircle(Offset(48 * s, 43 * s), 2.3 * s, dot);
    final smile = Path()
      ..moveTo(36 * s, 49 * s)
      ..quadraticBezierTo(40 * s, 53 * s, 44 * s, 49 * s);
    canvas.drawPath(smile, outline);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Scallop-shaped initial placeholder avatar (R-23 compliant placeholder).
class ScallopAvatar extends StatelessWidget {
  final String initial;
  final double size;

  const ScallopAvatar({
    super.key,
    this.initial = 'N',
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Avatar toko $initial',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _ScallopPainter(),
          child: Center(
            child: Text(
              initial,
              style: AppTypography.greetingName.copyWith(
                color: AppColors.onSage,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScallopPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = size.width * 0.48;
    const lobes = 10;
    final path = Path();
    for (var i = 0; i < lobes; i++) {
      final a1 = (i * 2 * math.pi) / lobes;
      final aMid = ((i + 0.5) * 2 * math.pi) / lobes;
      final a2 = ((i + 1) * 2 * math.pi) / lobes;
      final p1 = Offset(
        center.dx + outer * 0.86 * math.cos(a1),
        center.dy + outer * 0.86 * math.sin(a1),
      );
      final ctrl = Offset(
        center.dx + outer * 1.04 * math.cos(aMid),
        center.dy + outer * 1.04 * math.sin(aMid),
      );
      final p2 = Offset(
        center.dx + outer * 0.86 * math.cos(a2),
        center.dy + outer * 0.86 * math.sin(a2),
      );
      if (i == 0) path.moveTo(p1.dx, p1.dy);
      path.quadraticBezierTo(ctrl.dx, ctrl.dy, p2.dx, p2.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = AppColors.sage);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
