import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/voice_assistant_controller.dart';
import 'package:freelexity/services/voice_assistant/silence_detector.dart';
import 'package:freelexity/services/voice_assistant/speech_input.dart';
import 'package:freelexity/services/voice_assistant/whisper_speech_input.dart';
import 'package:record/record.dart';

import '../../helpers/voice_assistant_fakes.dart';

/// Stands in for the `record` plugin. On stop() it writes [audio] to the
/// requested path, like the real recorder leaves an .m4a file behind.
class FakeRecorder extends Fake implements AudioRecorder {
  bool permission = true;
  List<int> audio = [1, 2, 3, 4];
  String? path;
  RecordConfig? config;
  Duration? amplitudeInterval;
  int cancelCalls = 0;
  final amplitudes = StreamController<Amplitude>.broadcast();

  /// When set, start() waits for it, like the plugin opening the mic.
  Completer<void>? startGate;

  @override
  Future<bool> hasPermission({bool request = true}) async => permission;

  @override
  Future<void> start(RecordConfig config, {required String path}) async {
    this.config = config;
    this.path = path;
    if (startGate != null) await startGate!.future;
  }

  @override
  Stream<Amplitude> onAmplitudeChanged(Duration interval) {
    amplitudeInterval = interval;
    return amplitudes.stream;
  }

  @override
  Future<String?> stop() async {
    final target = path;
    if (target == null) return null;
    await File(target).writeAsBytes(audio);
    return target;
  }

  @override
  Future<void> cancel() async {
    cancelCalls++;
  }

  void level(double dbfs) =>
      amplitudes.add(Amplitude(current: dbfs, max: dbfs));
}

void main() {
  late Directory tempDir;
  late FakeRecorder recorder;
  late List<List<int>> transcribed;
  late Future<String> Function(List<int>) transcribe;
  late WhisperSpeechInput input;
  late List<double> levels;
  late int ends;
  late List<SpeechInputException> errors;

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

  Future<void> start() => input.start(
    SpeechInputCallbacks(
      onWords: (_) {},
      onLevel: levels.add,
      onEnd: () => ends++,
      onError: errors.add,
    ),
  );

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

  test('forwards levels and ends after speech then silence', () async {
    await start();

    for (var i = 0; i < 3; i++) {
      recorder.level(-10); // talking
    }
    for (var i = 0; i < 5; i++) {
      recorder.level(-70); // quiet
    }
    await pumpEventQueue();

    expect(levels.take(3), everyElement(greaterThan(0.8)));
    expect(levels.skip(3), everyElement(0.0));
    expect(ends, 1, reason: '300 ms of quiet after speech, reported once');
  });

  test('only quiet ends as "no speech" instead of a question', () async {
    await start();

    for (var i = 0; i < 12; i++) {
      recorder.level(-70); // 1.2 s of quiet, past the 1 s no-speech timeout
    }
    await pumpEventQueue();

    expect(ends, 0, reason: 'a silent clip must not be sent to Whisper');
    expect(errors.map((e) => e.kind), [SpeechInputErrorKind.noSpeech]);
  });

  test(
    'the assistant says it heard nothing and never transcribes silence',
    () async {
      final controller = VoiceAssistantController(
        speechInput: input,
        answerEngine: FakeAnswerEngine(),
        speechOutput: FakeSpeechOutput(),
      );
      addTearDown(controller.dispose);

      await controller.startListening();
      expect(controller.status, VoiceAssistantStatus.listening);
      for (var i = 0; i < 12; i++) {
        recorder.level(-70);
      }
      await pumpEventQueue();

      expect(controller.status, VoiceAssistantStatus.error);
      expect(controller.error!.kind, VoiceAssistantErrorKind.noSpeech);
      expect(transcribed, isEmpty);
      expect(recorder.cancelCalls, 1, reason: 'the silent clip is dropped');
    },
  );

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
