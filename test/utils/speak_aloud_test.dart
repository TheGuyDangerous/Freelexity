import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/audio_helpers.dart';

import '../helpers/speech/fake_flutter_tts.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('is heard in silent mode on iOS and gives the music back', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final tts = FakeFlutterTts();

    await speakAloud(tts, 'Hello');
    await speakAloud(tts, 'Again');

    const category = 'playback duckOthers interruptSpokenAudioAndMixWithOthers';
    expect(tts.calls, [category, 'speak Hello', category, 'speak Again']);
  });

  test('only speaks on Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final tts = FakeFlutterTts();

    await speakAloud(tts, 'Hello');

    expect(tts.calls, ['speak Hello']);
  });
}
