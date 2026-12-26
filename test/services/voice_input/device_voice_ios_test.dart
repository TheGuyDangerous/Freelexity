import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_input/device_voice_engine.dart';

import '../../helpers/voice_input/device_voice_setup.dart';

import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

void main() {
  setUpDeviceVoice();

  late bool microphone;

  late List<Locale> phoneLanguages;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    microphone = false;
    phoneLanguages = const [Locale('en', 'US')];
    engine = DeviceVoiceEngine(
      speech: speech,
      askForMicrophone: () async => microphone,
      languages: () => phoneLanguages,
    );
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  Future<List<String?>> listenedIn() async {
    speech.listenedIn.clear();
    await engine.prepare();
    await engine.start(record());
    await engine.cancel();
    return speech.listenedIn;
  }

  test('notices that only the microphone is not allowed', () async {
    speech.allowed = false;
    expect(await engine.prepare(), SpeechReadiness.permissionDenied);

    microphone = true;
    expect(await engine.prepare(), SpeechReadiness.ready);
  });

  test('listens in the first language of the phone it knows', () async {
    speech.languages = ['en-GB', 'en_US', 'hi-IN', 'zh-CN'];

    phoneLanguages = const [Locale('hi', 'IN'), Locale('en', 'IN')];
    expect(await listenedIn(), ['hi-IN']);
    phoneLanguages = const [Locale('en', 'US')];
    expect(await listenedIn(), ['en_US']);
    phoneLanguages = const [Locale('tlh'), Locale('en', 'IN')];
    expect(await listenedIn(), ['en-GB']);
    phoneLanguages = const [
      Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hans',
        countryCode: 'CN',
      ),
    ];
    expect(await listenedIn(), ['zh-CN']);
  });

  test('leaves the language to iOS when it knows none of them', () async {
    speech.languages = ['en-US'];
    phoneLanguages = const [Locale('tlh')];
    expect(await listenedIn(), [null]);

    speech
      ..languages = ['pa-IN']
      ..missing = 'pa-IN';
    phoneLanguages = const [Locale('pa', 'IN')];
    expect(await listenedIn(), ['pa-IN', null]);
  });
}
