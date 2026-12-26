import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/whisper_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late List<http.Request> requests;

  /// A service whose client records each request and answers with [reply].
  WhisperService serviceReplying(http.Response reply) {
    return WhisperService(
      client: MockClient((request) async {
        requests.add(request);
        return reply;
      }),
    );
  }

  final audio = utf8.encode('fake-m4a-bytes');

  setUp(() {
    requests = [];
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  group('WhisperService.transcribeAudio', () {
    test('refuses to run without a Groq key', () async {
      SharedPreferences.setMockInitialValues({});
      final service = serviceReplying(http.Response('{"text": "hi"}', 200));

      await expectLater(
        service.transcribeAudio(audio),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Groq API key is not set'),
          ),
        ),
      );
      expect(requests, isEmpty);
    });

    test('uploads the audio as multipart form data', () async {
      final service = serviceReplying(http.Response('{"text": "hi"}', 200));

      await service.transcribeAudio(audio);

      expect(requests, hasLength(1));
      final request = requests.single;
      expect(request.method, 'POST');
      expect(
        request.url,
        Uri.parse('https://api.groq.com/openai/v1/audio/transcriptions'),
      );
      expect(request.headers['Authorization'], 'Bearer test-key');
      expect(
        request.headers['content-type'],
        startsWith('multipart/form-data; boundary='),
      );

      final body = latin1.decode(request.bodyBytes);
      expect(body, contains('name="file"; filename="audio.m4a"'));
      expect(body, contains('fake-m4a-bytes'));
      expect(body, contains('name="model"\r\n\r\nwhisper-large-v3'));
      expect(body, contains('name="response_format"\r\n\r\njson'));
    });

    test('returns the transcribed text', () async {
      final service = serviceReplying(
        http.Response('{"text": "what is a jaguar"}', 200),
      );

      expect(await service.transcribeAudio(audio), 'what is a jaguar');
    });

    test('returns an empty string when the reply has no text', () async {
      final service = serviceReplying(http.Response('{"x_groq": {}}', 200));

      expect(await service.transcribeAudio(audio), '');
    });

    test('fails when the reply is not a JSON object with text', () async {
      for (final reply in [
        '["what is a jaguar"]',
        '{"text": 42}',
        'not json',
      ]) {
        final service = serviceReplying(http.Response(reply, 200));

        await expectLater(
          service.transcribeAudio(audio),
          throwsA(
            isA<Exception>().having(
              (e) => e.toString(),
              'message',
              contains('Error transcribing audio'),
            ),
          ),
          reason: reply,
        );
      }
    });

    test(
      'includes the status and body of a failed request in the error',
      () async {
        final service = serviceReplying(
          http.Response('{"error": "invalid key"}', 401),
        );

        await expectLater(
          service.transcribeAudio(audio),
          throwsA(
            isA<Exception>().having(
              (e) => e.toString(),
              'message',
              allOf(contains('401'), contains('invalid key')),
            ),
          ),
        );
      },
    );

    test('wraps a network failure in an exception', () async {
      final service = WhisperService(
        client: MockClient((_) async => throw const SocketException('offline')),
      );

      await expectLater(
        service.transcribeAudio(audio),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            allOf(contains('Error transcribing audio'), contains('offline')),
          ),
        ),
      );
    });

    test(
      'sends the upload through the default client when none is injected',
      () async {
        // request.send() asks http for a default client, and runWithClient
        // supplies this one; the app never passes a client.
        final text = await http.runWithClient(
          () => WhisperService().transcribeAudio(audio),
          () => MockClient((request) async {
            requests.add(request);
            return http.Response('{"text": "default client"}', 200);
          }),
        );

        expect(
          requests.single.url,
          Uri.parse('https://api.groq.com/openai/v1/audio/transcriptions'),
        );
        expect(requests.single.headers['Authorization'], 'Bearer test-key');
        expect(text, 'default client');
      },
    );
  });
}
