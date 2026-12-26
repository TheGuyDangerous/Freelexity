import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/groq/groq_api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/search/json_replies.dart';

void main() {
  test('answers in the app language when the question has none', () async {
    useLocale('fr');
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
    late http.Request sent;
    final service = GroqApiService(
      client: MockClient((request) async {
        sent = request;
        return chatReply('Un court résumé.');
      }),
    );

    await service.summarizeContent('Scraped page text', 'dart');

    final body = sentJson(sent);
    final user =
        ((body['messages'] as List<dynamic>).last
            as Map<String, dynamic>)['content'];
    expect(user, endsWith('If that is unclear, write in French.'));
  });

  test('explains a rejected key in Spanish', () async {
    useLocale('es');
    SharedPreferences.setMockInitialValues({'groqApiKey': 'k'});
    final service = GroqApiService(
      client: MockClient((_) async => http.Response('nope', 401)),
    );

    await expectLater(
      service.summarizeContent('c', 'q'),
      failsWith(contains('Clave de API no válida.')),
    );
  });

  test('names the timeout in French', () async {
    useLocale('fr');
    SharedPreferences.setMockInitialValues({'groqApiKey': 'k'});
    final service = GroqApiService(
      timeout: const Duration(seconds: 60),
      client: MockClient((_) async => throw TimeoutException('slow')),
    );

    await expectLater(
      service.summarizeContent('c', 'q'),
      failsWith(contains("Groq n'a pas répondu en moins de 60 secondes.")),
    );
  });

  test('asks for a key in Hindi', () async {
    useLocale('hi');
    SharedPreferences.setMockInitialValues({});

    await expectLater(
      GroqApiService().summarizeContent('c', 'q'),
      failsWith(contains('Groq API कुंजी सेट नहीं है।')),
    );
  });
}
