import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_input/voice_engine.dart';
import 'package:freelexity/services/voice_input/whisper_voice_engine.dart';
import 'package:record/record.dart';

import '../../helpers/plugin_mocks.dart';

/// A recorder that writes a small file instead of using the microphone.
class FakeRecorder extends Fake implements AudioRecorder {
  bool allowed = true;
  bool recording = false;
  bool disposed = false;
  String? path;
  final levels = StreamController<Amplitude>.broadcast(sync: true);

  void level(double dbfs) => levels.add(Amplitude(current: dbfs, max: dbfs));

  @override
  Future<bool> hasPermission({bool request = true}) async => allowed;

  @override
  Future<void> start(RecordConfig config, {required String path}) async {
    recording = true;
    this.path = path;
    File(path).writeAsBytesSync([1, 2, 3]);
  }

  @override
  Stream<Amplitude> onAmplitudeChanged(Duration interval) => levels.stream;

  @override
  Future<String?> stop() async {
    recording = false;
    return path;
  }

  @override
  Future<void> cancel() async {
    recording = false;
    File(path!).deleteSync();
  }

  @override
  Future<void> dispose() async => disposed = true;
}

void main() {
  late Directory directory;
  late FakeRecorder recorder;
  late WhisperVoiceEngine engine;
  late List<List<int>> transcribed;
  late int speech;
  late VoiceEngineEvents events;
  Object? transcribeError;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('whisper_engine_test');
    recorder = FakeRecorder();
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

  test('deletes the recording when the transcription fails', () async {
    transcribeError = Exception('offline');
    await engine.start(events);
    await engine.stop();

    await expectLater(engine.result(), throwsException);
    expect(directory.listSync(), isEmpty);
  });

  test('cancelling closes the recorder and deletes the recording', () async {
    await engine.start(events);
    await engine.cancel();

    expect(recorder.recording, isFalse);
    expect(directory.listSync(), isEmpty);
    expect(await engine.result(), '');
    expect(transcribed, isEmpty);
  });

  test('gives the sound back to other apps on iOS after recording', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final session = mockAudioSessionChannel();

    await engine.start(events);
    expect(session, isEmpty);
    await engine.stop();
    expect(session.map((call) => call.method), ['release']);
    await engine.cancel();
    expect(session, hasLength(1), reason: 'nothing was recording');

    await engine.start(events);
    await engine.cancel();
    expect(session, hasLength(2));
  });

  test('disposing frees the recorder', () async {
    await engine.dispose();
    expect(recorder.disposed, isTrue);
  });
}
