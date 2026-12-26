import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/listening/silence_detector.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';
import 'package:freelexity/services/voice_assistant/listening/whisper_speech_input.dart';

import 'fake_recorder.dart';

late Directory tempDir;
late FakeRecorder recorder;
late List<List<int>> transcribed;
late Future<String> Function(List<int>) transcribe;
late WhisperSpeechInput input;
late List<double> levels;
late int ends;
late List<SpeechInputException> errors;

void setUpWhisperSpeech() {
  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('whisper_input_test');
    recorder = FakeRecorder();
    transcribed = [];
    transcribe = (audio) async {
      transcribed.add(audio);
      return '  What is the speed of light?  ';
    };
    input = WhisperSpeechInput(
      recorder: recorder,
      transcribe: (audio) => transcribe(audio),
      temporaryDirectory: () async => tempDir,
      silenceDetector: () => SilenceDetector(
        silenceAfterSpeech: const Duration(milliseconds: 300),
        noSpeechTimeout: const Duration(seconds: 1),
      ),
    );
    levels = [];
    ends = 0;
    errors = [];
  });

  tearDown(() async {
    await recorder.amplitudes.close();
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });
}

Future<void> start() => input.start(
  SpeechInputCallbacks(
    onWords: (_) {},
    onLevel: levels.add,
    onEnd: () => ends++,
    onError: errors.add,
  ),
);
