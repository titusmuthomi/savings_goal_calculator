import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Line chart of projected balance with a dashed line at the target.
class BalanceChartPainter extends CustomPainter {
  BalanceChartPainter({
    required this.balances,
    required this.target,
    required this.lineColor,
    required this.targetColor,
    required this.gridColor,
  });

  final List<double> balances;
  final double target;
  final Color lineColor;
  final Color targetColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (balances.isEmpty || size.width <= 0 || size.height <= 0) return;
    final maxY = math.max(target, balances.reduce(math.max)) * 1.05;
    if (maxY <= 0) return;

    double yFor(double v) => size.height - (v / maxY) * size.height;
    final n = balances.length;
    final dx = n > 1 ? size.width / (n - 1) : 0.0;

    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // Area under the curve.
    final area = Path()..moveTo(0, size.height);
    for (var i = 0; i < n; i++) {
      area.lineTo(i * dx, yFor(balances[i]));
    }
    area
      ..lineTo((n - 1) * dx, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = lineColor.withAlpha(45));

    // Balance line.
    final line = Path()..moveTo(0, yFor(balances.first));
    for (var i = 1; i < n; i++) {
      line.lineTo(i * dx, yFor(balances[i]));
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );

    // Dashed target line.
    final ty = yFor(target);
    final dash = Paint()
      ..color = targetColor
      ..strokeWidth = 2;
    for (var x = 0.0; x < size.width; x += 12) {
      canvas.drawLine(
        Offset(x, ty),
        Offset(math.min(x + 6, size.width), ty),
        dash,
      );
    }
  }

  @override
  bool shouldRepaint(BalanceChartPainter old) =>
      old.balances != balances ||
      old.target != target ||
      old.lineColor != lineColor ||
      old.targetColor != targetColor ||
      old.gridColor != gridColor;
}
