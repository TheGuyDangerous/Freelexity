import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/speech/whisper_speech_setup.dart';

void main() {
  setUpWhisperSpeech();

  test('a cancel while the recorder is starting still stops it', () async {
    recorder.startGate = Completer();
    final starting = start();
    await pumpEventQueue();

    final cancelling = input.cancel();
    recorder.startGate!.complete();
    await starting;
    await cancelling;

    expect(recorder.cancelCalls, 1, reason: 'the mic must not stay open');
    recorder.level(-10);
    await pumpEventQueue();
    expect(levels, isEmpty);
    expect(await input.stop(), '');
  });

  test(
    'a stop while the recorder is starting drops it and hears nothing',
    () async {
      recorder.startGate = Completer();
      final starting = start();
      await pumpEventQueue();

      final stopping = input.stop();
      recorder.startGate!.complete();
      await starting;

      expect(await stopping, '');
      expect(recorder.cancelCalls, 1);
      expect(transcribed, isEmpty);
    },
  );

  test('cancel drops the recording and stops reporting levels', () async {
    await start();

    await input.cancel();
    recorder.level(-10);
    await pumpEventQueue();

    expect(recorder.cancelCalls, 1);
    expect(levels, isEmpty);
    expect(await input.stop(), '', reason: 'nothing left to transcribe');
    expect(transcribed, isEmpty);
  });
}
