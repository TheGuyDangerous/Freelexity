import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'voice_orb_painter.dart';

class VoiceWave {
  final double waterLevel;
  final double amplitude;
  final double phase;
  final double opacity;

  const VoiceWave({
    required this.waterLevel,
    required this.amplitude,
    required this.phase,
    required this.opacity,
  });

  void paint(Canvas canvas, Size size) {
    final surface = size.height * (1 - waterLevel);
    final height = size.shortestSide / 2 * amplitude;
    final area = Rect.fromLTRB(0, surface - height, size.width, size.height);
    final gradient = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        for (final color in VoiceOrbPainter.waveColors)
          color.withValues(alpha: opacity),
      ],
    );
    canvas.drawPath(
      _path(size, surface, height),
      Paint()..shader = gradient.createShader(area),
    );
  }

  Path _path(Size size, double surface, double height) {
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2) {
      final angle = 2 * math.pi * (x / size.width * 1.5 + phase);
      path.lineTo(x, surface + height * math.sin(angle));
    }
    return path
      ..lineTo(size.width, size.height)
      ..close();
  }
}
