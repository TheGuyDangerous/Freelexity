import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle_mode.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_orb_painter.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_ripple_painter.dart';

void main() {
  test('repaint only when something changed', () {
    VoiceOrbPainter orb({double phase = 0}) => VoiceOrbPainter(
      mode: VoiceCircleMode.listening,
      phase: phase,
      rise: 1,
      level: 0.2,
    );

    expect(orb().shouldRepaint(orb()), isFalse);
    expect(orb(phase: 0.3).shouldRepaint(orb()), isTrue);
    expect(
      VoiceRipplePainter(
        level: 0.2,
        progress: 0.1,
      ).shouldRepaint(VoiceRipplePainter(level: 0.2, progress: 0.1)),
      isFalse,
    );
    expect(
      VoiceRipplePainter(
        level: 0.9,
        progress: 0.1,
      ).shouldRepaint(VoiceRipplePainter(level: 0.2, progress: 0.1)),
      isTrue,
    );
  });
}
