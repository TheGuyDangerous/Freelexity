import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_input/voice_engine.dart';
import 'package:freelexity/services/voice_input/whisper_voice_engine.dart';

import 'fake_voice_recorder.dart';

late Directory directory;
late FakeVoiceRecorder recorder;
late WhisperVoiceEngine engine;
late List<List<int>> transcribed;
late int speech;
late VoiceEngineEvents events;
Object? transcribeError;

void setUpWhisperVoice() {
  setUp(() {
    directory = Directory.systemTemp.createTempSync('whisper_engine_test');
    recorder = FakeVoiceRecorder();
    transcribed = [];
    transcribeError = null;
    speech = 0;
    events = VoiceEngineEvents(
      onWords: (_) => fail('Whisper has no live words'),
      onSpeech: () => speech++,
      onStopped: () => fail('The recorder does not stop by itself'),
      onError: (error) => fail('$error'),
    );
    engine = WhisperVoiceEngine(
      recorder: recorder,
      directory: () async => directory,
      transcribe: (audio) async {
        transcribed.add(audio);
        if (transcribeError != null) throw transcribeError!;
        return ' Hello there. ';
      },
    );
  });
  tearDown(() => directory.deleteSync(recursive: true));
}
