import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Per-core bar model used by the live Silicon Die matrix in `HardwareTelemetryCard`.
class TelemetryCoreBarData {
  const TelemetryCoreBarData({
    required this.label,
    required this.ratio,
    required this.color,
    required this.isPrime,
  });

  final String label;
  final double ratio;
  final Color color;
  final bool isPrime;
}

/// Custom painter rendering the SoC temperature gradient curve and optional CPU load overlay.
class TelemetryOscilloscopePainter extends CustomPainter {
  const TelemetryOscilloscopePainter({
    required this.temps,
    required this.loads,
    required this.accent,
    required this.gridColor,
    required this.loadColor,
    required this.dotRingColor,
  });

  final List<double> temps;
  final List<double> loads;
  final Color accent;
  final Color gridColor;
  final Color loadColor;
  final Color dotRingColor;

  @override
  void paint(Canvas canvas, Size size) {
    // Horizontal reference guides
    _drawDashedLine(
      canvas,
      Offset(0, size.height * 0.28),
      Offset(size.width, size.height * 0.28),
      gridColor,
      strokeWidth: 1.0,
    );
    _drawDashedLine(
      canvas,
      Offset(0, size.height * 0.62),
      Offset(size.width, size.height * 0.62),
      gridColor,
      strokeWidth: 1.0,
    );

    if (loads.length >= 2) {
      final loadSeries = _buildSeries(
        loads,
        size,
        minVal: 10.0,
        maxVal: 100.0,
      );
      _drawDashedPath(canvas, loadSeries.path, loadColor, strokeWidth: 1.2);
    }

    if (temps.isNotEmpty) {
      final normalized =
          temps.length >= 2 ? temps : <double>[temps.first, temps.first];
      final tempSeries = _buildSeries(
        normalized,
        size,
        minVal: 28.0,
        maxVal: 75.0,
      );

      final fillPath = Path.from(tempSeries.path)
        ..lineTo(tempSeries.last.dx, size.height)
        ..lineTo(0, size.height)
        ..close();

      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(0, size.height),
            [
              accent.withValues(alpha: 0.22),
              accent.withValues(alpha: 0.02),
            ],
          ),
      );

      canvas.drawPath(
        tempSeries.path,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      canvas.drawCircle(
        tempSeries.last,
        2.8,
        Paint()..color = accent,
      );
      canvas.drawCircle(
        tempSeries.last,
        2.8,
        Paint()
          ..color = dotRingColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  ({Path path, Offset last}) _buildSeries(
    List<double> values,
    Size size, {
    required double minVal,
    required double maxVal,
  }) {
    final points = <Offset>[];
    final drawWidth = math.max(1.0, size.width - 3.0);
    final step = drawWidth / (values.length - 1);
    final range = (maxVal - minVal).clamp(1.0, 200.0);
    for (var i = 0; i < values.length; i++) {
      final x = i * step;
      final clamped = values[i].clamp(minVal, maxVal);
      final y = size.height -
          ((clamped - minVal) / range) * (size.height - 10) -
          5;
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    if (points.length == 2) {
      path.lineTo(points.last.dx, points.last.dy);
    } else {
      for (var i = 1; i < points.length - 1; i++) {
        final midX = (points[i].dx + points[i + 1].dx) / 2;
        final midY = (points[i].dy + points[i + 1].dy) / 2;
        path.quadraticBezierTo(points[i].dx, points[i].dy, midX, midY);
      }
      path.lineTo(points.last.dx, points.last.dy);
    }
    return (path: path, last: points.last);
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color, {
    required double strokeWidth,
  }) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
    _drawDashedPath(canvas, path, color, strokeWidth: strokeWidth);
  }

  void _drawDashedPath(
    Canvas canvas,
    Path source,
    Color color, {
    required double strokeWidth,
  }) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final metric in source.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final next = (dist + 3.5).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist += 7.0;
      }
    }
  }

  @override
  bool shouldRepaint(covariant TelemetryOscilloscopePainter oldDelegate) =>
      oldDelegate.temps != temps ||
      oldDelegate.loads != loads ||
      oldDelegate.accent != accent ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.loadColor != loadColor ||
      oldDelegate.dotRingColor != dotRingColor;
}
