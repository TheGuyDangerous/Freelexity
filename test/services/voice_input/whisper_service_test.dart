import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_input/whisper_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/voice_input/whisper_service_setup.dart';

void main() {
  setUpWhisperService();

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

  test(
    'sends the upload through the default client when none is injected',
    () async {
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
}
