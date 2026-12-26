import 'package:flutter_test/flutter_test.dart';

import '../../helpers/voice_input/whisper_voice_setup.dart';

import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

void main() {
  setUpWhisperVoice();

  test('knows when the microphone is not allowed', () async {
    expect(await engine.prepare(), SpeechReadiness.ready);
    recorder.allowed = false;
    expect(await engine.prepare(), SpeechReadiness.permissionDenied);
  });

  test('records, transcribes and deletes the recording', () async {
    await engine.start(events);
    expect(recorder.recording, isTrue);

    await engine.stop();
    expect(recorder.recording, isFalse);
    expect(await engine.result(), 'Hello there.');

    expect(transcribed, [
      [1, 2, 3],
    ]);
    expect(directory.listSync(), isEmpty);
  });

  test('reports speech from the input level', () async {
    await engine.start(events);
    recorder
      ..level(-55)
      ..level(-20)
      ..level(-54);
    expect(speech, 1);

    await engine.stop();
    recorder.level(-20);
    expect(speech, 1);
  });

  test('does not send silence to Whisper', () async {
    await engine.start(events);
    await engine.stop();

    expect(await engine.result(silent: true), '');
    expect(transcribed, isEmpty);
    expect(directory.listSync(), isEmpty);
  });
}
