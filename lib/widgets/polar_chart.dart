import 'dart:math';
import 'package:flutter/material.dart';

class ChartData {
  final List<double> values;
  final Color color;
  final String label;

  ChartData({required this.values, required this.color, required this.label});
}

class PolarChart extends StatelessWidget {
  final List<ChartData> datasets;
  final List<String> labels;
  final List<double> angles;
  final double maxValue;

  const PolarChart({
    super.key,
    required this.datasets,
    required this.labels,
    required this.angles,
    this.maxValue = 100.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(350, 350),
      painter: _PolarChartPainter(
        datasets: datasets,
        labels: labels,
        axisAngles: angles,
        maxValue: maxValue,
      ),
    );
  }
}

class _PolarChartPainter extends CustomPainter {
  final List<ChartData> datasets;
  final List<String> labels;
  final List<double> axisAngles;
  final double maxValue;

  _PolarChartPainter({
    required this.datasets,
    required this.labels,
    required this.axisAngles,
    required this.maxValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 40;

    _drawGridAndAxes(canvas, center, radius);

    for (final data in datasets) {
      _drawSingleDataset(canvas, center, radius, data);
    }
  }

  void _drawSingleDataset(
    Canvas canvas,
    Offset center,
    double radius,
    ChartData data,
  ) {
    final int n = data.values.length;
    if (n == 0) return;

    final path = Path();
    final List<Offset> vertices = [];

    for (int i = 0; i < n; i++) {
      final r = (data.values[i] / maxValue) * radius;
      final theta = axisAngles[i];
      final p = Offset(center.dx + r * cos(theta), center.dy + r * sin(theta));
      vertices.add(p);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();

    final paintFill = Paint()
      ..color = data.color.withOpacity(0.25)
      ..style = PaintingStyle.fill;
    final paintStroke = Paint()
      ..color = data.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawPath(path, paintFill);
    canvas.drawPath(path, paintStroke);

    for (int i = 0; i < n; i++) {
      _drawValueText(
        canvas,
        vertices[i],
        data.values[i].toStringAsFixed(0),
        data.color,
        center,
      );
    }
  }

  void _drawGridAndAxes(Canvas canvas, Offset center, double radius) {
    final paintGrid = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..style = PaintingStyle.stroke;
    final paintAxis = Paint()
      ..color = Colors.grey.withOpacity(0.5)
      ..style = PaintingStyle.stroke;

    for (int i = 1; i <= 5; i++) {
      canvas.drawCircle(center, radius * (i / 5), paintGrid);
    }

    for (int i = 0; i < axisAngles.length; i++) {
      final angle = axisAngles[i];
      final p2 = Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );
      canvas.drawLine(center, p2, paintAxis);
      _drawAxisLabel(canvas, center, radius + 20, angle, labels[i]);
    }
  }

  void _drawAxisLabel(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
    String text,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.black, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    final position = Offset(
      center.dx + radius * cos(angle) - painter.width / 2,
      center.dy + radius * sin(angle) - painter.height / 2,
    );
    painter.paint(canvas, position);
  }

  void _drawValueText(
    Canvas canvas,
    Offset point,
    String text,
    Color color,
    Offset center,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color.withOpacity(0.9),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final direction = point - center;
    final textOffset = Offset.fromDirection(
      direction.direction,
      direction.distance + 10,
    );
    final position = Offset(
      center.dx + textOffset.dx - painter.width / 2,
      center.dy + textOffset.dy - painter.height / 2,
    );

    canvas.drawCircle(point, 3.0, Paint()..color = color);
    painter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
