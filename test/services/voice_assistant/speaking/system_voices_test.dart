import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:freelexity/services/voice_assistant/speaking/system_voices.dart';

class _FakeTts extends Fake implements FlutterTts {
  _FakeTts(this.voices);

  final Object? voices;

  @override
  Future<dynamic> get getVoices async {
    if (voices is Exception) throw voices!;
    return voices;
  }
}

void main() {
  test('lists the voices of one language, sorted', () async {
    final voices = SystemVoices(
      tts: _FakeTts([
        {'name': 'fr-fr-x-frd-local', 'locale': 'fr-FR'},
        {'name': 'en-us-x-sfg-local', 'locale': 'en-US'},
        {'name': 'fr-ca-x-cab-local', 'locale': 'fr-CA'},
        {'name': 'fr-fr-x-fra-local', 'locale': 'fr_FR'},
        {'name': 'broken'},
        {'name': 'fr-fr-x-frd-local', 'locale': 'fr-FR'},
      ]),
    );

    expect(await voices.forLanguage('fr'), const [
      SystemVoice(name: 'fr-ca-x-cab-local', locale: 'fr-CA'),
      SystemVoice(name: 'fr-fr-x-frd-local', locale: 'fr-FR'),
      SystemVoice(name: 'fr-fr-x-fra-local', locale: 'fr_FR'),
    ]);
  });

  test('lists nothing when the engine fails or answers oddly', () async {
    expect(
      await SystemVoices(tts: _FakeTts(Exception('no engine')))
          .forLanguage('en'),
      isEmpty,
    );
    expect(
      await SystemVoices(tts: _FakeTts('voices')).forLanguage('en'),
      isEmpty,
    );
  });
}
