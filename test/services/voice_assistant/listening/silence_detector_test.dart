import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/listening/silence_detector.dart';

void main() {
  const ms = Duration(milliseconds: 1);

  group('SilenceDetector', () {
    test('keeps listening while the user talks', () {
      final detector = SilenceDetector();

      for (var t = 0; t < 5000; t += 100) {
        expect(detector.add(0.6, ms * t), isFalse);
      }
      expect(detector.heardSpeech, isTrue);
    });

    test('ends after 1.5 s of quiet once speech was heard', () {
      final detector = SilenceDetector();
      detector.add(0.7, ms * 1000);

      expect(detector.add(0.1, ms * 2000), isFalse);
      expect(detector.add(0.1, ms * 2400), isFalse);
      expect(detector.add(0.1, ms * 2500), isTrue);
    });

    test('a new word restarts the quiet timer', () {
      final detector = SilenceDetector();
      detector.add(0.7, ms * 1000);
      detector.add(0.1, ms * 2000);
      detector.add(0.5, ms * 2200);

      expect(detector.add(0.1, ms * 2600), isFalse);
      expect(detector.add(0.1, ms * 3700), isTrue);
    });

    test('gives up when nothing is said', () {
      final detector = SilenceDetector();

      expect(detector.add(0.1, ms * 7900), isFalse);
      expect(detector.add(0.1, ms * 8000), isTrue);
      expect(detector.heardSpeech, isFalse);
    });

    test('stops at the maximum length even mid-sentence', () {
      final detector = SilenceDetector(maxDuration: const Duration(seconds: 2));

      expect(detector.add(0.9, ms * 1900), isFalse);
      expect(detector.add(0.9, ms * 2000), isTrue);
    });
  });

  group('normalizeDbfs', () {
    test('maps the recorder range to 0..1', () {
      expect(SilenceDetector.normalizeDbfs(-160), 0);
      expect(SilenceDetector.normalizeDbfs(-50), 0);
      expect(SilenceDetector.normalizeDbfs(-27.5), closeTo(0.5, 1e-9));
      expect(SilenceDetector.normalizeDbfs(-5), 1);
      expect(SilenceDetector.normalizeDbfs(0), 1);
      expect(SilenceDetector.normalizeDbfs(double.nan), 0);
    });
  });
}
