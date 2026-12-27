import 'package:flutter/widgets.dart';

class SkeletonPainter extends CustomPainter {
  static const double _light = 240;

  final BuildContext context;
  final Animation<double> wave;
  final Color color;
  final Color highlight;
  final double radius;
  final double screenWidth;

  SkeletonPainter({
    required this.context,
    required this.wave,
    required this.color,
    required this.highlight,
    required this.radius,
    required this.screenWidth,
  }) : super(repaint: wave);

  @override
  void paint(Canvas canvas, Size size) {
    final box = context.findRenderObject()! as RenderBox;
    final left = box.localToGlobal(Offset.zero).dx;
    final start = wave.value * (screenWidth + _light) - _light - left;
    final paint = Paint()
      ..shader = LinearGradient(colors: [color, highlight, color])
          .createShader(Rect.fromLTWH(start, 0, _light, size.height));

    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      paint,
    );
  }

  @override
  bool shouldRepaint(SkeletonPainter oldDelegate) =>
      color != oldDelegate.color ||
      highlight != oldDelegate.highlight ||
      wave != oldDelegate.wave;
}
