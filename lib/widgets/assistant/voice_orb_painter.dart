import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'voice_circle.dart';
import 'voice_circle_mode.dart';
import 'voice_wave.dart';

class VoiceOrbPainter extends CustomPainter {
  static const Color waveBackground = Color(0xFF00296B);
  static const List<Color> waveColors = [VoiceCircle.deepBlue, Colors.white];
  static const Color lightBlue = Color(0xFF66A3FF);

  final VoiceCircleMode mode;
  final double phase;
  final double rise;
  final double level;

  VoiceOrbPainter({
    required this.mode,
    required this.phase,
    required this.rise,
    required this.level,
  });

  double get waterLevel => rise * (0.35 + 0.45 * level);

  double get waveAmplitude => 0.04 + 0.12 * level;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circle = Rect.fromCircle(
      center: rect.center,
      radius: size.shortestSide / 2,
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(circle));
    if (mode == VoiceCircleMode.listening) {
      canvas.drawRect(rect, Paint()..color = waveBackground);
      _wave(phase + 0.5, opacity: 0.45).paint(canvas, size);
      _wave(phase, opacity: 1).paint(canvas, size);
    } else {
      canvas.drawRect(rect, Paint()..shader = _turningGradient(rect));
    }
    canvas.restore();
  }

  VoiceWave _wave(double phase, {required double opacity}) => VoiceWave(
    waterLevel: waterLevel,
    amplitude: waveAmplitude,
    phase: phase,
    opacity: opacity,
  );

  Shader _turningGradient(Rect rect) {
    final angle = phase * 2 * math.pi;
    final begin = Alignment(math.cos(angle), math.sin(angle));
    return LinearGradient(
      begin: begin,
      end: -begin,
      colors: const [Colors.white, lightBlue, VoiceCircle.deepBlue],
      stops: const [0, 0.45, 1],
    ).createShader(rect);
  }

  @override
  bool shouldRepaint(VoiceOrbPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.phase != phase ||
      oldDelegate.rise != rise ||
      oldDelegate.level != level;
}
