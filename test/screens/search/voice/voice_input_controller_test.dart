import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/voice_input/voice_input_setup.dart';

import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';
import 'package:freelexity/screens/search/voice/voice_input_status.dart';

void main() {
  setUpVoiceInput();

  test('twice opens the microphone once', () {
    timed((time) {
      voice.start();
      voice.start();
      time.flushMicrotasks();
      voice.start();
      time.flushMicrotasks();
      expect(device.calls, ['prepare', 'start']);

      voice.cancel();
    });
  });

  test('again works after a session, and forgets the old problem', () {
    timed((time) {
      startListening(time);
      time.elapse(const Duration(seconds: 5));
      expect(voice.problem, isNotNull);

      startListening(time);
      expect(voice.problem, isNull);
      device.events.onWords('second try');
      time.elapse(const Duration(seconds: 3));
      expect(finished, ['second try']);
    });
  });

  test('without the permission says so and stays off', () {
    timed((time) {
      device.availability = SpeechReadiness.permissionDenied;
      voice.start();
      time.flushMicrotasks();

      expect(voice.status, VoiceInputStatus.idle);
      expect(voice.problem, VoiceInputProblem.permissionDenied);
      expect(device.calls, ['prepare']);

      voice.clearProblem();
      expect(voice.problem, isNull);
    });
  });

  test('without a recogniser says so', () {
    timed((time) {
      device.availability = SpeechReadiness.unavailable;
      voice.start();
      time.flushMicrotasks();

      expect(voice.status, VoiceInputStatus.idle);
      expect(voice.problem, VoiceInputProblem.unavailable);
    });
  });

  test('that fails closes the microphone', () {
    timed((time) {
      device.startError = Exception('no input');
      voice.start();
      time.flushMicrotasks();

      expect(device.micOn, isFalse);
      expect(voice.status, VoiceInputStatus.idle);
      expect(voice.problem, VoiceInputProblem.failed);
    });
  });

  test('is dropped when cancelled during the permission question', () {
    timed((time) {
      device.prepareGate = Completer();
      voice.start();
      time.flushMicrotasks();
      voice.cancel();
      expect(voice.status, VoiceInputStatus.idle);

      device.prepareGate!.complete();
      time.flushMicrotasks();
      expect(device.calls, ['prepare']);
      expect(voice.status, VoiceInputStatus.idle);
    });
  });
}
