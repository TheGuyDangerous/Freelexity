import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/speaking/eleven_labs_exception.dart';
import 'package:freelexity/services/voice_assistant/speaking/eleven_labs_voice.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/speech/eleven_labs_api_setup.dart';

void main() {
  setUp(requests.clear);

  test('reads text with the voice in the multilingual model', () async {
    final audio = await api((_) async => http.Response.bytes(mp3, 200))
        .speech('Paris is the capital of France.', voiceId: 'voice-1');

    expect(audio, mp3);
    final request = requests.single;
    expect(
      request.url.toString(),
      'https://api.elevenlabs.io/v1/text-to-speech/voice-1?output_format=mp3_44100_128',
    );
    expect(request.headers['xi-api-key'], 'sk_test');
    expect(jsonDecode(request.body), {
      'text': 'Paris is the capital of France.',
      'model_id': 'eleven_multilingual_v2',
    });
  });

  test('lists the account voices by name', () async {
    final voices = await api(
      (_) async => http.Response(
        jsonEncode({
          'voices': [
            {'voice_id': 'b', 'name': 'rachel'},
            {'voice_id': 'a', 'name': 'Adam'},
            {'name': 'no id'},
          ],
        }),
        200,
      ),
    ).voices();

    expect(voices, const [
      ElevenLabsVoice(id: 'a', name: 'Adam'),
      ElevenLabsVoice(id: 'b', name: 'rachel'),
    ]);
    expect(requests.single.url.path, '/v1/voices');
  });

  test('explains failures in the app language', () async {
    final strings = useLocale('fr');
    final cases = <Future<http.Response> Function(http.Request), String>{
      (_) async => http.Response('', 401): strings.elevenLabsKeyRejected,
      (_) async => http.Response('', 429): strings.elevenLabsRateLimited,
      (_) async => http.Response('', 500): strings.elevenLabsFailed('500'),
      (_) async => throw http.ClientException('offline'):
          strings.elevenLabsUnreachable,
    };
    for (final MapEntry(key: answer, value: message) in cases.entries) {
      await expectLater(
        api(answer).speech('Bonjour', voiceId: 'v'),
        throwsA(
          isA<ElevenLabsException>().having(
            (e) => e.message,
            'message',
            message,
          ),
        ),
      );
    }
  });
}
