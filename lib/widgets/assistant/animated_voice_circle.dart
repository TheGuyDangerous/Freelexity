import 'package:material_ui/material_ui.dart';

import 'voice_circle_mode.dart';
import 'voice_circle_motion.dart';
import 'voice_circle_ring.dart';
import 'voice_ripple_painter.dart';

class AnimatedVoiceCircle extends StatelessWidget {
  final VoiceCircleMode mode;
  final double level;
  final double size;
  final double intensity;
  final VoiceCircleMotion motion;

  const AnimatedVoiceCircle({
    super.key,
    required this.mode,
    required this.level,
    required this.size,
    required this.intensity,
    required this.motion,
  });

  @override
  Widget build(BuildContext context) {
    final listening = mode == VoiceCircleMode.listening;

    return TweenAnimationBuilder<double>(
      tween: Tween(end: listening ? (level * intensity).clamp(0.0, 1.0) : 0),
      duration: const Duration(milliseconds: 50),
      builder: (context, level, _) => AnimatedBuilder(
        animation: motion.changes,
        builder: (context, _) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (listening)
              CustomPaint(
                key: const ValueKey('voice-circle-ripple'),
                size: Size.square(size),
                painter: VoiceRipplePainter(
                  level: level,
                  progress: motion.wave.value,
                ),
              ),
            VoiceCircleRing(
              mode: mode,
              level: level,
              size: size,
              intensity: intensity,
              motion: motion,
            ),
            if (mode == VoiceCircleMode.processing)
              SizedBox.square(
                dimension: size - size * VoiceCircleRing.widthFactor,
                child: const CircularProgressIndicator(
                  key: ValueKey('voice-circle-loader'),
                  strokeWidth: 3,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
