import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/voice_input/voice_input_setup.dart';

import 'package:freelexity/screens/search/voice/voice_input_status.dart';

void main() {
  setUpVoiceInput();

  setUp(() => voice.useWhisper = true);

  test('stops 3 seconds after the last speech and transcribes it', () {
    timed((time) {
      startListening(time);
      expect(device.calls, isEmpty);
      for (var i = 0; i < 70; i++) {
        time.elapse(const Duration(milliseconds: 100));
        whisper.events.onSpeech();
      }
      time.elapse(const Duration(milliseconds: 2900));
      expect(whisper.micOn, isTrue);

      whisper
        ..words = 'How do planes fly?'
        ..resultGate = Completer();
      time.elapse(const Duration(milliseconds: 100));
      expect(whisper.micOn, isFalse);
      expect(voice.isListening, isFalse);
      expect(voice.isProcessing, isTrue);

      whisper.resultGate!.complete();
      time.flushMicrotasks();
      expect(voice.status, VoiceInputStatus.idle);
      expect(words, ['How do planes fly?']);
      expect(finished, ['How do planes fly?']);
    });
  });

  test('says so when the transcription fails', () {
    timed((time) {
      startListening(time);
      whisper.events.onSpeech();
      whisper.resultError = Exception('401');
      voice.stop();
      time.flushMicrotasks();

      expect(voice.status, VoiceInputStatus.idle);
      expect(voice.problem, VoiceInputProblem.transcriptionFailed);
      expect(finished, isEmpty);
    });
  });

  test('drops the transcription when it is cancelled', () {
    timed((time) {
      startListening(time);
      whisper
        ..words = 'too late'
        ..resultGate = Completer();
      voice.stop();
      time.flushMicrotasks();
      expect(voice.isProcessing, isTrue);

      voice.cancel();
      whisper.resultGate!.complete();
      time.flushMicrotasks();

      expect(voice.status, VoiceInputStatus.idle);
      expect(words, isEmpty);
      expect(finished, isEmpty);
    });
  });
}
