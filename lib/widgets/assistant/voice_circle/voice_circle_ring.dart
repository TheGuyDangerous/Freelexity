import 'package:material_ui/material_ui.dart';

import 'voice_circle.dart';
import 'voice_circle_mode.dart';
import 'voice_circle_motion.dart';
import 'voice_orb_painter.dart';

class VoiceCircleRing extends StatelessWidget {
  static const double widthFactor = 0.08;

  final VoiceCircleMode mode;
  final double level;
  final double size;
  final double intensity;
  final VoiceCircleMotion motion;

  const VoiceCircleRing({
    super.key,
    required this.mode,
    required this.level,
    required this.size,
    required this.intensity,
    required this.motion,
  });

  @override
  Widget build(BuildContext context) {
    final ringWidth = size * widthFactor;

    return Transform.scale(
      key: const ValueKey('voice-circle-pulse'),
      scale: VoiceCircle.pulseScale(
        mode,
        motion.pulse.value,
        intensity: intensity,
      ),
      child: Container(
        key: const ValueKey('voice-circle-ring'),
        width: size,
        height: size,
        padding: EdgeInsets.all(ringWidth),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xCC000000),
          boxShadow: [
            BoxShadow(
              color: Color(0x59000000),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: CustomPaint(
          key: const ValueKey('voice-circle-orb'),
          size: Size.square(size - 2 * ringWidth),
          painter: VoiceOrbPainter(
            mode: mode,
            phase: motion.wave.value,
            rise: motion.rise.value,
            level: level,
          ),
        ),
      ),
    );
  }
}
