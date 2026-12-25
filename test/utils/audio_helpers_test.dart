import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:freelexity/utils/audio_helpers.dart';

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
  group('initializeTts', () {
    test('sets US English at normal pitch and half speed', () async {
      final tts = FakeFlutterTts();

      await initializeTts(tts);

      expect(tts.calls, ['language en-US', 'pitch 1.0', 'rate 0.5']);
    });
  });
}
