import 'package:material_ui/material_ui.dart';

import 'voice_circle_mode.dart';

class VoiceCircleMotion {
  static const _idlePulse = Duration(milliseconds: 1800);
  static const _respondingPulse = Duration(milliseconds: 900);

  final AnimationController pulse;
  final AnimationController wave;
  final AnimationController rise;

  VoiceCircleMotion(TickerProvider vsync)
    : pulse = AnimationController(vsync: vsync),
      wave = AnimationController(
        vsync: vsync,
        duration: const Duration(milliseconds: 1600),
      ),
      rise = AnimationController(
        vsync: vsync,
        duration: const Duration(milliseconds: 600),
      );

  Listenable get changes => Listenable.merge([pulse, wave, rise]);

  void change({VoiceCircleMode? from, required VoiceCircleMode to}) {
    switch (to) {
      case VoiceCircleMode.idle:
      case VoiceCircleMode.responding:
        pulse.duration = to == VoiceCircleMode.idle
            ? _idlePulse
            : _respondingPulse;
        pulse.repeat(reverse: true);
        wave.repeat();
        rise.value = 0;
      case VoiceCircleMode.listening:
        pulse.reset();
        wave.repeat();
        if (from != VoiceCircleMode.listening) rise.forward(from: 0);
      case VoiceCircleMode.processing:
        pulse.reset();
        wave.stop();
        rise.value = 0;
    }
  }

  void holdStill(VoiceCircleMode mode) {
    pulse.reset();
    wave.reset();
    rise.value = mode == VoiceCircleMode.listening ? 1 : 0;
  }

  void dispose() {
    pulse.dispose();
    wave.dispose();
    rise.dispose();
  }
}
