import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/audio_clip_player.dart';
import 'package:freelexity/services/voice_assistant/elevenlabs_speech_output.dart';
import 'package:freelexity/services/voice_assistant/fallback_speech_output.dart';
import 'package:freelexity/services/voice_assistant/speech_output.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/l10n.dart';

class _FakePlayer implements AudioClipPlayer {
  final List<Uint8List> played = [];
  int stops = 0;

  @override
  Future<void> play(Uint8List bytes) async => played.add(bytes);

  @override
  Future<void> stop() async => stops++;
}

class _FakeOutput implements SpeechOutput {
  _FakeOutput({this.error});

  final Object? error;
  final List<String> spoken = [];
  int stops = 0;

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
    if (error case final error?) throw error;
  }

  @override
  Future<void> stop() async => stops++;
}

void main() {
  final mp3 = Uint8List.fromList([0x49, 0x44, 0x33, 4, 0]);
  late List<http.Request> requests;

  setUp(() => requests = []);

  ElevenLabsApi api(Future<http.Response> Function(http.Request) answer) =>
      ElevenLabsApi(
        apiKey: ' sk_test ',
        client: MockClient((request) {
          requests.add(request);
          return answer(request);
        }),
      );

  group('ElevenLabsApi', () {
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
  });

  group('ElevenLabsSpeechOutput', () {
    test('plays what ElevenLabs read', () async {
      final player = _FakePlayer();
      final output = ElevenLabsSpeechOutput(
        api: api((_) async => http.Response.bytes(mp3, 200)),
        voiceId: 'voice-1',
        player: player,
      );

      await output.speak('Hello.');

      expect(player.played.single, mp3);
    });

    test('plays nothing when stopped while ElevenLabs reads', () async {
      final reply = Completer<http.Response>();
      final player = _FakePlayer();
      final output = ElevenLabsSpeechOutput(
        api: api((_) => reply.future),
        voiceId: 'voice-1',
        player: player,
      );

      final speaking = output.speak('A long answer.');
      await pumpEventQueue();
      await output.stop();
      reply.complete(http.Response.bytes(mp3, 200));
      await speaking;

      expect(player.played, isEmpty);
      expect(player.stops, 1);
    });

    test('says nothing for blank text', () async {
      final output = ElevenLabsSpeechOutput(
        api: api((_) async => fail('nothing to read')),
        voiceId: 'v',
        player: _FakePlayer(),
      );

      await output.speak('  ');
      expect(requests, isEmpty);
    });
  });

  group('FallbackSpeechOutput', () {
    test('uses the phone voice when ElevenLabs fails', () async {
      final primary = _FakeOutput(
        error: const ElevenLabsException('no connection'),
      );
      final fallback = _FakeOutput();

      await FallbackSpeechOutput(
        primary: primary,
        fallback: fallback,
      ).speak('Paris.');

      expect(primary.spoken, ['Paris.']);
      expect(fallback.spoken, ['Paris.']);
    });

    test('keeps to ElevenLabs when it works', () async {
      final primary = _FakeOutput();
      final fallback = _FakeOutput();

      await FallbackSpeechOutput(
        primary: primary,
        fallback: fallback,
      ).speak('Paris.');

      expect(fallback.spoken, isEmpty);
    });

    test('stop silences both', () async {
      final primary = _FakeOutput();
      final fallback = _FakeOutput();

      await FallbackSpeechOutput(primary: primary, fallback: fallback).stop();

      expect([primary.stops, fallback.stops], [1, 1]);
    });
  });
}
