import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_input/speech_level_detector.dart';

void main() {
  /// How many of [levels] count as speech, after the ones in [before].
  int speech(List<double> levels, {List<double> before = const []}) {
    final detector = SpeechLevelDetector();
    before.forEach(detector.isSpeech);
    return levels.where(detector.isSpeech).length;
  }

  test('hears speech in a quiet room, and the pauses in it', () {
    final before = List.filled(5, -55.0);

    expect(speech([-20, -18, -30, -35], before: before), 4);
    expect(speech(List.filled(30, -52.0), before: before), 0);
  });

  test('steady noise is not speech, however loud', () {
    expect(speech(List.filled(100, -25.0)), 0);
    expect(speech([-12, -10, -14], before: List.filled(10, -28.0)), 3);
  });

  test('hears someone who talks right away, from the first pause on', () {
    expect(speech([-20, -45, -20, -22]), 2);
  });

  test('ignores readings the recorder makes up before it has audio', () {
    expect(speech([-160, -120, double.negativeInfinity, double.nan]), 0);
    // They must not count as a silent room either.
    expect(speech(List.filled(20, -25.0), before: [-160, -120]), 0);
  });

  test('gets used to noise that starts later', () {
    final detector = SpeechLevelDetector();
    for (var i = 0; i < 10; i++) {
      detector.isSpeech(-60);
    }
    final heard = [for (var i = 0; i < 300; i++) detector.isSpeech(-30)];

    expect(heard.first, isTrue);
    expect(heard.last, isFalse);
  });
}
