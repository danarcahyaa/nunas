import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

/// Daily / hourly profit area chart (DESIGN.md 7).
class ProfitAreaChart extends StatelessWidget {
  final List<int> values;

  const ProfitAreaChart({super.key, required this.values});

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);

    return Semantics(
      label:
          'Grafik tren laba, ${values.length} transaksi, rentang ${formatRp(minV)} hingga ${formatRp(maxV)}',
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.stroke),
        ),
        child: CustomPaint(
          painter: _AreaChartPainter(values: values),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _AreaChartPainter extends CustomPainter {
  final List<int> values;

  const _AreaChartPainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    final guidePaint = Paint()
      ..color = AppColors.stroke
      ..strokeWidth = 1;
    for (final factor in [0.25, 0.5, 0.75]) {
      final y = size.height * factor;
      for (double x = 0; x < size.width; x += 8) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 4, size.width), y),
          guidePaint,
        );
      }
    }

    final minV = values.reduce(math.min).toDouble();
    final maxV = values.reduce(math.max).toDouble();
    final span = (maxV - minV) == 0 ? 1.0 : (maxV - minV);

    final pts = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : (i / (values.length - 1)) * size.width;
      final norm = (values[i] - minV) / span;
      final y = size.height - 10 - norm * (size.height - 20);
      pts.add(Offset(x, y));
    }

    if (pts.length == 1) {
      canvas.drawCircle(pts.first, 5, Paint()..color = AppColors.terracotta);
      return;
    }

    final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      linePath.lineTo(pts[i].dx, pts[i].dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();

    final areaPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.terracottaSoft, Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(areaPath, areaPaint);

    final strokePaint = Paint()
      ..color = AppColors.terracotta
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, strokePaint);

    final dotPaint = Paint()..color = AppColors.terracotta;
    for (final pt in pts) {
      canvas.drawCircle(pt, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AreaChartPainter oldDelegate) =>
      oldDelegate.values != values;
}
