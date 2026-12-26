import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/voice_input/whisper_voice_setup.dart';

void main() {
  setUpWhisperVoice();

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
