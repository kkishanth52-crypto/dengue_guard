import 'package:flutter/material.dart';

import '../constants.dart';

/// Simple 7-day temperature line chart (no external chart package needed).
class TempChart extends StatelessWidget {
  const TempChart({super.key, required this.temps, required this.labels});

  /// One value per day, null = no log that day.
  final List<double?> temps;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 200,
      width: double.infinity,
      child: CustomPaint(
        painter: _TempChartPainter(
          temps: temps,
          labels: labels,
          lineColor: cs.primary,
          gridColor: cs.outlineVariant,
          textColor: cs.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _TempChartPainter extends CustomPainter {
  _TempChartPainter({
    required this.temps,
    required this.labels,
    required this.lineColor,
    required this.gridColor,
    required this.textColor,
  });

  final List<double?> temps;
  final List<String> labels;
  final Color lineColor;
  final Color gridColor;
  final Color textColor;

  static const double _minT = 36;
  static const double _maxT = 41;

  void _text(Canvas canvas, String s, double x, double y, {bool rightAlign = false}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: 11, color: textColor)),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = rightAlign ? x - tp.width : x - tp.width / 2;
    tp.paint(canvas, Offset(dx, y));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const left = 34.0, right = 12.0, top = 10.0, bottom = 24.0;
    final w = size.width - left - right;
    final h = size.height - top - bottom;
    final n = temps.length;

    double yOf(double t) =>
        top + h * (1 - (t.clamp(_minT, _maxT).toDouble() - _minT) / (_maxT - _minT));
    double xOf(int i) => left + (n == 1 ? w / 2 : w * i / (n - 1));

    // Grid lines + y labels
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var t = _minT.toInt(); t <= _maxT.toInt(); t++) {
      final y = yOf(t.toDouble());
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), grid);
      _text(canvas, '$t', left - 6, y - 7, rightAlign: true);
    }

    // Fever threshold line
    final feverPaint = Paint()
      ..color = Colors.red.shade300
      ..strokeWidth = 1.5;
    final fy = yOf(feverThreshold);
    canvas.drawLine(Offset(left, fy), Offset(size.width - right, fy), feverPaint);

    // X labels
    for (var i = 0; i < n; i++) {
      _text(canvas, labels[i], xOf(i), size.height - bottom + 6);
    }

    // Line between consecutive logged days
    final line = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < n - 1; i++) {
      final a = temps[i], b = temps[i + 1];
      if (a != null && b != null) {
        canvas.drawLine(Offset(xOf(i), yOf(a)), Offset(xOf(i + 1), yOf(b)), line);
      }
    }

    // Points + values
    final dot = Paint()..color = lineColor;
    for (var i = 0; i < n; i++) {
      final t = temps[i];
      if (t == null) continue;
      canvas.drawCircle(Offset(xOf(i), yOf(t)), 5, dot);
      _text(canvas, t.toStringAsFixed(1), xOf(i), yOf(t) - 20);
    }
  }

  @override
  bool shouldRepaint(covariant _TempChartPainter old) => true;
}
