import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_input/whisper_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/voice_input/whisper_service_setup.dart';

void main() {
  setUpWhisperService();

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

  test('fails when the reply is not a JSON object with text', () async {
    for (final reply in ['["what is a jaguar"]', '{"text": 42}', 'not json']) {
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
}
