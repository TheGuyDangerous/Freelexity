import 'package:material_ui/material_ui.dart';

import 'voice_circle.dart';

class VoiceRipplePainter extends CustomPainter {
  final double level;
  final double progress;

  VoiceRipplePainter({required this.level, required this.progress});

  double get haloScale => 1.04 + 0.26 * level;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      radius * haloScale,
      Paint()
        ..color = VoiceCircle.deepBlue.withValues(alpha: 0.18 + 0.32 * level),
    );
    for (var i = 0; i < 2; i++) {
      final t = (progress + i / 2) % 1;
      canvas.drawCircle(
        center,
        radius * (1 + (0.15 + 0.45 * level) * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(
            alpha: (0.15 + 0.5 * level) * (1 - t),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(VoiceRipplePainter oldDelegate) =>
      oldDelegate.level != level || oldDelegate.progress != progress;
}
