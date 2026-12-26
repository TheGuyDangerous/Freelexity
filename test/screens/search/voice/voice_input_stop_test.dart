import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/voice_input/voice_input_setup.dart';

import 'package:freelexity/screens/search/voice/voice_input_status.dart';

void main() {
  setUpVoiceInput();

  test('ends the session and searches for the words', () {
    timed((time) {
      startListening(time);
      device.events.onWords('blue sky');
      voice.stop();
      time.flushMicrotasks();

      expect(device.micOn, isFalse);
      expect(finished, ['blue sky']);
    });
  });

  test('stays until the microphone is really closed', () {
    timed((time) {
      startListening(time);
      device.stopGate = Completer();
      voice.stop();
      time.elapse(const Duration(seconds: 10));
      expect(voice.isListening, isTrue);

      device.stopGate!.complete();
      time.flushMicrotasks();
      expect(voice.isListening, isFalse);
    });
  });

  test('says nothing when the user stops before talking', () {
    timed((time) {
      startListening(time);
      voice.stop();
      time.flushMicrotasks();

      expect(voice.problem, isNull);
      expect(finished, isEmpty);
    });
  });

  test('pressed twice stops and searches once', () {
    timed((time) {
      startListening(time);
      device.events.onWords('blue sky');
      voice.stop();
      voice.stop();
      time.flushMicrotasks();

      expect(device.calls.where((call) => call == 'stop'), hasLength(1));
      expect(finished, ['blue sky']);
    });
  });

  test('works while the microphone is still opening', () {
    timed((time) {
      device.startGate = Completer();
      voice.start();
      time.flushMicrotasks();
      voice.stop();
      time.flushMicrotasks();
      expect(voice.isListening, isTrue, reason: 'it is about to open');

      device.startGate!.complete();
      time.flushMicrotasks();
      expect(device.micOn, isFalse);
      expect(voice.status, VoiceInputStatus.idle);
      expect(finished, isEmpty);
    });
  });

  test('closes the microphone another way when stopping fails', () {
    timed((time) {
      startListening(time);
      device.events.onWords('blue sky');
      device.stopError = Exception('engine busy');
      voice.stop();
      time.flushMicrotasks();

      expect(device.calls, contains('cancel'));
      expect(device.micOn, isFalse);
      expect(finished, ['blue sky']);
    });
  });
}
