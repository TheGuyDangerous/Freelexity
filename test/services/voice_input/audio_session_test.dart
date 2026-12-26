import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_input/audio_session.dart';

import '../../helpers/app/plugin_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test(
    'asks iOS to release the audio session, and nothing of Android',
    () async {
      final calls = mockAudioSessionChannel();

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await releaseAudioSession();
      expect(calls, isEmpty);

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await releaseAudioSession();
      expect(calls.single.method, 'release');
    },
  );

  test('does not fail when iOS cannot do it', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    await expectLater(releaseAudioSession(), completes);
  });

  test('the iOS app answers on the same channel and tells the other apps', () {
    final swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();

    expect(swift, contains('"freelexity/audio_session"'));
    expect(swift, contains('"release"'));
    expect(swift, contains('.notifyOthersOnDeactivation'));
  });
}
