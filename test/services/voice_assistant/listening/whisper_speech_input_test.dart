import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import '../../../helpers/speech/whisper_speech_setup.dart';

void main() {
  setUpWhisperSpeech();

  test('prepare follows the recorder permission', () async {
    expect(await input.prepare(), SpeechReadiness.ready);
    recorder.permission = false;
    expect(await input.prepare(), SpeechReadiness.permissionDenied);
  });

  test('records an m4a file into the temporary directory', () async {
    await start();

    expect(recorder.path, startsWith(tempDir.path));
    expect(recorder.path, endsWith('.m4a'));
    expect(recorder.amplitudeInterval, const Duration(milliseconds: 100));
  });

  test('stop sends the recording to Whisper and deletes it', () async {
    await start();

    final words = await input.stop();

    expect(words, 'What is the speed of light?');
    expect(transcribed, [
      [1, 2, 3, 4],
    ]);
    expect(File(recorder.path!).existsSync(), isFalse);
  });

  test(
    'a failed transcription is a speech error and still cleans up',
    () async {
      transcribe = (_) async => throw Exception('Groq API key is not set');
      await start();

      await expectLater(
        input.stop(),
        throwsA(
          isA<SpeechInputException>().having(
            (e) => e.kind,
            'kind',
            SpeechInputErrorKind.failed,
          ),
        ),
      );
      expect(File(recorder.path!).existsSync(), isFalse);
    },
  );

  test('an empty recording is not sent', () async {
    recorder.audio = [];
    await start();

    expect(await input.stop(), '');
    expect(transcribed, isEmpty);
  });
}
