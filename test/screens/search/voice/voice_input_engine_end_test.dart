import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/voice_input/voice_input_setup.dart';

import 'package:freelexity/screens/search/voice/voice_input_status.dart';

void main() {
  setUpVoiceInput();

  test('when the engine ends the session, and searches once', () {
    timed((time) {
      startListening(time);
      device.events.onWords('tallest building');
      device.events.onStopped();
      device.events.onStopped();
      time.elapse(const Duration(minutes: 2));

      expect(voice.status, VoiceInputStatus.idle);
      expect(finished, ['tallest building']);
      expect(device.calls, ['prepare', 'start', 'stop', 'result']);
    });
  });

  test('when the engine ends the session while it is still opening', () {
    timed((time) {
      device.startGate = Completer();
      voice.start();
      time.flushMicrotasks();
      device.events.onStopped();
      device.startGate!.complete();
      time.flushMicrotasks();

      expect(device.micOn, isFalse);
      expect(voice.status, VoiceInputStatus.idle);
    });
  });

  test('an engine error closes the microphone and does not search', () {
    timed((time) {
      startListening(time);
      device.events.onWords('half a');
      device.events.onError('error_network');
      time.flushMicrotasks();

      expect(device.micOn, isFalse);
      expect(voice.status, VoiceInputStatus.idle);
      expect(voice.problem, VoiceInputProblem.failed);
      expect(finished, isEmpty);
    });
  });
}
