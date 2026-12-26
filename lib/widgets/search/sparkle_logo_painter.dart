import 'dart:math';

import 'package:material_ui/material_ui.dart';

class SparkleLogoPainter extends CustomPainter {
  final Color color;

  SparkleLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 4;
    final smallRadius = radius * 0.6;
    final offset = Offset(radius * 0.8, -radius * 0.8);

    _drawSparkle(canvas, center, radius, paint);
    _drawSparkle(canvas, center + offset, smallRadius, paint);
    _drawSparkle(canvas, center - offset, smallRadius, paint);
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();

    for (var i = 0; i < 4; i++) {
      final angle = i * (3.14159 / 2);
      final outerX = center.dx + cos(angle) * radius;
      final outerY = center.dy + sin(angle) * radius;
      final innerX = center.dx + cos(angle + 3.14159 / 4) * (radius * 0.4);
      final innerY = center.dy + sin(angle + 3.14159 / 4) * (radius * 0.4);

      if (i == 0) {
        path.moveTo(outerX, outerY);
      } else {
        path.lineTo(outerX, outerY);
      }
      path.lineTo(innerX, innerY);
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(SparkleLogoPainter oldDelegate) =>
      color != oldDelegate.color;
}
