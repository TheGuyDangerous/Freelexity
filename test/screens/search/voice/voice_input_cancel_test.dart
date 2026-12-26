import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/voice_input/voice_input_setup.dart';

import 'package:freelexity/screens/search/voice/voice_input_status.dart';

void main() {
  setUpVoiceInput();

  test('closes the microphone and ignores everything that comes later', () {
    timed((time) {
      startListening(time);
      device.events.onWords('one');
      final late = device.events;
      voice.cancel();
      expect(voice.isListening, isTrue, reason: 'it is still closing');
      time.flushMicrotasks();
      expect(device.micOn, isFalse);

      late.onWords('one two');
      late.onStopped();
      late.onError('error_client');
      time.elapse(const Duration(minutes: 2));

      expect(words, ['one']);
      expect(finished, isEmpty);
      expect(voice.problem, isNull);
      expect(voice.status, VoiceInputStatus.idle);

      startListening(time);
      late.onWords('one two');
      late.onSpeech();
      late.onError('error_client');
      late.onStopped();
      time.elapse(const Duration(milliseconds: 4900));
      expect(words, ['one']);
      expect(voice.status, VoiceInputStatus.listening);
      voice.cancel();
    });
  });

  test('while the microphone is closing drops the search', () {
    timed((time) {
      startListening(time);
      device.events.onWords('one');
      device.stopGate = Completer();
      voice.stop();
      time.flushMicrotasks();
      voice.cancel();
      device.stopGate!.complete();
      time.flushMicrotasks();

      expect(voice.status, VoiceInputStatus.idle);
      expect(finished, isEmpty);
    });
  });

  test('disposing closes the microphone, then frees the engines', () {
    timed((time) {
      startListening(time);
      voice.dispose();
      time.flushMicrotasks();

      expect(device.micOn, isFalse);
      expect(device.disposed, isTrue);
      expect(whisper.disposed, isTrue);
      expect(finished, isEmpty);
    });
  });
}
