import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/groq/groq_api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/search/json_replies.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'groqApiKey': 'k'}));

  test('explains a rejected key', () async {
    final service = GroqApiService(
      client: MockClient((_) async => http.Response('{}', 401)),
    );

    await expectLater(
      service.summarizeContent('c', 'q'),
      failsWith(contains('Invalid API key')),
    );
  });

  test('explains a rate limit', () async {
    final service = GroqApiService(
      client: MockClient((_) async => http.Response('{}', 429)),
    );

    await expectLater(
      service.summarizeContent('c', 'q'),
      failsWith(contains('Rate limit exceeded')),
    );
  });

  test('reports other server errors with their status code', () async {
    final service = GroqApiService(
      client: MockClient((_) async => http.Response('boom', 503)),
    );

    await expectLater(
      service.summarizeContent('c', 'q'),
      failsWith(contains('503 - boom')),
    );
  });

  test('times out instead of waiting forever', () async {
    final service = GroqApiService(
      timeout: const Duration(milliseconds: 20),
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(seconds: 2));
        return chatReply('too late');
      }),
    );

    await expectLater(
      service.summarizeContent('c', 'q'),
      failsWith(contains('did not answer within')),
    );
  });

  test('explains a network failure', () async {
    final service = GroqApiService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );

    await expectLater(
      service.summarizeContent('c', 'q'),
      failsWith(contains('Could not reach Groq')),
    );
  });

  test('rejects a reply without a summary', () async {
    final service = GroqApiService(
      client: MockClient((_) async => http.Response('{"choices": []}', 200)),
    );

    await expectLater(
      service.summarizeContent('c', 'q'),
      failsWith(contains('could not read')),
    );
  });
}
