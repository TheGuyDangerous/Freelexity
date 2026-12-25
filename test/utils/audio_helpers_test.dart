import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:freelexity/utils/audio_helpers.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// A speech recognizer whose availability the test decides.
class FakeSpeechToText extends Fake implements SpeechToText {
  FakeSpeechToText({required this.available});

  final bool available;
  var initializeCalls = 0;

  @override
  Future<bool> initialize({
    SpeechErrorListener? onError,
    SpeechStatusListener? onStatus,
    dynamic debugLogging = false,
    Duration finalTimeout = SpeechToText.defaultFinalTimeout,
    List<SpeechConfigOption>? options,
  }) async {
    initializeCalls++;
    return available;
  }
}

/// A text-to-speech engine that records the settings it is given.
class FakeFlutterTts extends Fake implements FlutterTts {
  final calls = <String>[];

  @override
  Future<dynamic> setLanguage(String language) async => calls.add('language $language');

  @override
  Future<dynamic> setPitch(double pitch) async => calls.add('pitch $pitch');

  @override
  Future<dynamic> setSpeechRate(double rate) async => calls.add('rate $rate');
}

void main() {
  late List<String?> logs;
  late DebugPrintCallback realDebugPrint;

  setUp(() {
    logs = [];
    realDebugPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message);
  });

  tearDown(() => debugPrint = realDebugPrint);

  group('initializeSpeech', () {
    test('initializes the recognizer quietly when speech is available', () async {
      final speech = FakeSpeechToText(available: true);

      await initializeSpeech(speech);

      expect(speech.initializeCalls, 1);
      expect(logs, isEmpty);
    });

    test('logs when the user has not allowed speech recognition', () async {
      final speech = FakeSpeechToText(available: false);

      await initializeSpeech(speech);

      expect(speech.initializeCalls, 1);
      expect(logs, ['The user has denied the use of speech recognition.']);
    });
  });

  group('initializeTts', () {
    test('sets US English at normal pitch and half speed', () async {
      final tts = FakeFlutterTts();

      await initializeTts(tts);

      expect(tts.calls, ['language en-US', 'pitch 1.0', 'rate 0.5']);
    });
  });
}
