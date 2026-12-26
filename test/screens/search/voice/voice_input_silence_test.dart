import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/voice_input/voice_input_setup.dart';

import 'package:freelexity/screens/search/voice/voice_input_status.dart';

void main() {
  setUpVoiceInput();

  test('after 3 seconds of silence, and searches once', () {
    timed((time) {
      startListening(time);
      time.elapse(const Duration(seconds: 1));
      device.events.onWords('who owns');
      time.elapse(const Duration(milliseconds: 2900));
      device.events.onWords('who owns antarctica');
      time.elapse(const Duration(milliseconds: 2900));
      expect(voice.isListening, isTrue);
      expect(device.micOn, isTrue);

      device.words = 'Who owns Antarctica';
      time.elapse(const Duration(milliseconds: 100));

      expect(device.micOn, isFalse);
      expect(voice.status, VoiceInputStatus.idle);
      expect(words, ['who owns', 'who owns antarctica', 'Who owns Antarctica']);
      expect(finished, ['Who owns Antarctica']);
    });
  });

  test('after 5 seconds when nothing is said, without a search', () {
    timed((time) {
      startListening(time);
      time.elapse(const Duration(milliseconds: 4900));
      expect(voice.isListening, isTrue);

      time.elapse(const Duration(milliseconds: 100));

      expect(device.micOn, isFalse);
      expect(voice.status, VoiceInputStatus.idle);
      expect(voice.problem, VoiceInputProblem.nothingHeard);
      expect(finished, isEmpty);
      expect(device.calls.last, 'result (silent)');
    });
  });

  test('repeated words are not new speech', () {
    timed((time) {
      startListening(time);
      device.events.onWords('hello');
      time.elapse(const Duration(seconds: 2));
      device.events.onWords('hello');
      time.elapse(const Duration(seconds: 1));

      expect(device.micOn, isFalse);
      expect(finished, ['hello']);
    });
  });

  test('after a minute, even when the talking goes on', () {
    timed((time) {
      startListening(time);
      for (var second = 1; second < 60; second++) {
        time.elapse(const Duration(seconds: 1));
        device.events.onWords('word $second');
      }
      expect(voice.isListening, isTrue);

      time.elapse(const Duration(seconds: 1));

      expect(device.micOn, isFalse);
      expect(finished, ['word 59']);
    });
  });
}
