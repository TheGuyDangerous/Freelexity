import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/groq_api_service.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n.dart';

http.Response _completion(String text) => http.Response(
  jsonEncode({
    'choices': [
      {
        'message': {'role': 'assistant', 'content': text},
      },
    ],
  }),
  200,
);

Matcher _failsWith(String fragment) => throwsA(
  isA<SummarizationException>().having(
    (e) => e.message,
    'message',
    contains(fragment),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GroqApiService.summarizeContent', () {
    test('fails without a Groq key and sends nothing', () async {
      SharedPreferences.setMockInitialValues({});
      var calls = 0;
      final service = GroqApiService(
        client: MockClient((_) async {
          calls++;
          return _completion('unused');
        }),
      );

      await expectLater(
        service.summarizeContent('content', 'query'),
        _failsWith('Groq API key is not set'),
      );
      expect(calls, 0);
    });

    test('posts the summarizer prompt and returns the reply', () async {
      SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
      late http.Request sent;
      final service = GroqApiService(
        client: MockClient((request) async {
          sent = request;
          return _completion('A short summary.');
        }),
      );

      final summary = await service.summarizeContent(
        'Scraped page text',
        'what is dart',
      );

      expect(summary, 'A short summary.');
      expect(sent.method, 'POST');
      expect(
        sent.url.toString(),
        'https://api.groq.com/openai/v1/chat/completions',
      );
      expect(sent.headers['Authorization'], 'Bearer test-key');
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['model'], GroqApiService.model);
      expect(body['max_tokens'], 1000);
      expect(body['temperature'], 0.2);
      final messages = (body['messages'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      expect(messages.first['role'], 'system');
      expect(messages.first['content'], SummarizationPrompt.system);
      expect(
        messages.last['content'],
        'Query: what is dart\nContent: Scraped page text',
      );
    });

    test('chat sends any prompt with its own limits', () async {
      SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
      late http.Request sent;
      final service = GroqApiService(
        client: MockClient((request) async {
          sent = request;
          return _completion('1. Why?');
        }),
      );

      final reply = await service.chat(
        system: 'Suggest questions.',
        user: 'Query: q',
        maxTokens: 350,
        temperature: 0.7,
      );

      expect(reply, '1. Why?');
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['model'], GroqApiService.model);
      expect(body['max_tokens'], 350);
      expect(body['temperature'], 0.7);
      expect((body['messages'] as List<dynamic>).first, {
        'role': 'system',
        'content': 'Suggest questions.',
      });
    });

    test('asks for the summary in the app language', () async {
      useLocale('fr');
      SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
      late http.Request sent;
      final service = GroqApiService(
        client: MockClient((request) async {
          sent = request;
          return _completion('Un court résumé.');
        }),
      );

      await service.summarizeContent('Scraped page text', 'what is dart');

      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      final system =
          ((body['messages'] as List<dynamic>).first
              as Map<String, dynamic>)['content'];
      expect(system, endsWith('Write your answer in French.'));
    });

    test('explains a rejected key', () async {
      SharedPreferences.setMockInitialValues({'groqApiKey': 'bad'});
      final service = GroqApiService(
        client: MockClient((_) async => http.Response('{}', 401)),
      );

      await expectLater(
        service.summarizeContent('c', 'q'),
        _failsWith('Invalid API key'),
      );
    });

    test('explains a rate limit', () async {
      SharedPreferences.setMockInitialValues({'groqApiKey': 'k'});
      final service = GroqApiService(
        client: MockClient((_) async => http.Response('{}', 429)),
      );

      await expectLater(
        service.summarizeContent('c', 'q'),
        _failsWith('Rate limit exceeded'),
      );
    });

    test('reports other server errors with their status code', () async {
      SharedPreferences.setMockInitialValues({'groqApiKey': 'k'});
      final service = GroqApiService(
        client: MockClient((_) async => http.Response('boom', 503)),
      );

      await expectLater(
        service.summarizeContent('c', 'q'),
        _failsWith('503 - boom'),
      );
    });

    test('times out instead of waiting forever', () async {
      SharedPreferences.setMockInitialValues({'groqApiKey': 'k'});
      final service = GroqApiService(
        timeout: const Duration(milliseconds: 20),
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(seconds: 2));
          return _completion('too late');
        }),
      );

      await expectLater(
        service.summarizeContent('c', 'q'),
        _failsWith('did not answer within'),
      );
    });

    test('explains a network failure', () async {
      SharedPreferences.setMockInitialValues({'groqApiKey': 'k'});
      final service = GroqApiService(
        client: MockClient((_) async => throw http.ClientException('offline')),
      );

      await expectLater(
        service.summarizeContent('c', 'q'),
        _failsWith('Could not reach Groq'),
      );
    });

    test('rejects a reply without a summary', () async {
      SharedPreferences.setMockInitialValues({'groqApiKey': 'k'});
      final service = GroqApiService(
        client: MockClient((_) async => http.Response('{"choices": []}', 200)),
      );

      await expectLater(
        service.summarizeContent('c', 'q'),
        _failsWith('could not read'),
      );
    });
  });

  group('GroqApiService.validateApiKey', () {
    test('is true when Groq accepts the key', () async {
      late http.Request sent;
      final service = GroqApiService(
        client: MockClient((request) async {
          sent = request;
          return _completion('Hi');
        }),
      );

      expect(await service.validateApiKey('candidate'), isTrue);
      expect(sent.headers['Authorization'], 'Bearer candidate');
    });

    test('is false when Groq rejects the key or cannot be reached', () async {
      final rejected = GroqApiService(
        client: MockClient((_) async => http.Response('{}', 401)),
      );
      final offline = GroqApiService(
        client: MockClient((_) async => throw http.ClientException('offline')),
      );

      expect(await rejected.validateApiKey('k'), isFalse);
      expect(await offline.validateApiKey('k'), isFalse);
    });
  });

  group('in the app language', () {
    test('explains a rejected key in Spanish', () async {
      useLocale('es');
      SharedPreferences.setMockInitialValues({'groqApiKey': 'k'});
      final service = GroqApiService(
        client: MockClient((_) async => http.Response('nope', 401)),
      );

      await expectLater(
        service.summarizeContent('c', 'q'),
        _failsWith('Clave de API no válida.'),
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
        _failsWith("Groq n'a pas répondu en moins de 60 secondes."),
      );
    });

    test('asks for a key in Hindi', () async {
      useLocale('hi');
      SharedPreferences.setMockInitialValues({});

      await expectLater(
        GroqApiService().summarizeContent('c', 'q'),
        _failsWith('Groq API कुंजी सेट नहीं है।'),
      );
    });
  });
}
