import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/determiner_agent_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A Groq chat completion whose message content is [content].
http.Response groqReply(String content, {int status = 200}) {
  return http.Response(
    jsonEncode({
      'choices': [
        {
          'message': {'role': 'assistant', 'content': content},
        },
      ],
    }),
    status,
  );
}

void main() {
  late List<http.Request> requests;

  /// A service whose client records each request and answers with [reply].
  DeterminerAgentService serviceReplying(http.Response reply) {
    return DeterminerAgentService(
      client: MockClient((request) async {
        requests.add(request);
        return reply;
      }),
    );
  }

  setUp(() {
    requests = [];
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  group('DeterminerAgentService.detectAmbiguity', () {
    test(
      'treats an empty query as unambiguous without calling the API',
      () async {
        final service = serviceReplying(groqReply('{}'));

        final result = await service.detectAmbiguity('   ');

        expect(result.isAmbiguous, isFalse);
        expect(result.ambiguityType, 'none');
        expect(result.confidenceScore, 0.0);
        expect(requests, isEmpty);
      },
    );

    test(
      'always marks "Trapti Sharma" as an ambiguous name, offline',
      () async {
        SharedPreferences.setMockInitialValues({});
        final service = serviceReplying(groqReply('{}'));

        final result = await service.detectAmbiguity('Who is Trapti Sharma?');

        expect(result.isAmbiguous, isTrue);
        expect(result.confidenceScore, 1.0);
        expect(result.ambiguityType, 'named_entity');
        expect(result.originalQuery, 'Who is Trapti Sharma?');
        expect(requests, isEmpty);
      },
    );

    test('skips the API when detection is turned off in settings', () async {
      SharedPreferences.setMockInitialValues({
        'groqApiKey': 'test-key',
        'enableAmbiguityDetection': false,
      });
      final service = serviceReplying(groqReply('{}'));

      final result = await service.detectAmbiguity('jaguar');

      expect(result.isAmbiguous, isFalse);
      expect(result.ambiguityType, 'disabled');
      expect(requests, isEmpty);
    });

    test('skips the API when there is no Groq key', () async {
      SharedPreferences.setMockInitialValues({});
      final service = serviceReplying(groqReply('{}'));

      final result = await service.detectAmbiguity('jaguar');

      expect(result.isAmbiguous, isFalse);
      expect(result.ambiguityType, 'api_key_missing');
      expect(requests, isEmpty);
    });

    test('posts the query to the Groq chat completions API', () async {
      final service = serviceReplying(
        groqReply(
          '{"isAmbiguous": false, "confidenceScore": 0.1, "ambiguityType": "none"}',
        ),
      );

      await service.detectAmbiguity('jaguar speed');

      expect(requests, hasLength(1));
      final request = requests.single;
      expect(request.method, 'POST');
      expect(
        request.url,
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
      );
      expect(request.headers['Authorization'], 'Bearer test-key');
      expect(request.headers['Content-Type'], startsWith('application/json'));

      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['model'], 'llama-3.3-70b-versatile');
      expect(body['max_tokens'], 100);
      expect(body['temperature'], 0.1);
      final messages = (body['messages'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      expect(messages.first['role'], 'system');
      expect(messages.first['content'], contains('Ambiguity Determiner Agent'));
      expect(messages.last, {'role': 'user', 'content': 'jaguar speed'});
    });

    test(
      'reports an ambiguous query that reaches the default threshold',
      () async {
        final service = serviceReplying(
          groqReply(
            '{"isAmbiguous": true, "confidenceScore": 0.45, "ambiguityType": "homonym"}',
          ),
        );

        final result = await service.detectAmbiguity('jaguar');

        expect(result.isAmbiguous, isTrue);
        expect(result.confidenceScore, 0.45);
        expect(result.ambiguityType, 'homonym');
        expect(result.originalQuery, 'jaguar');
      },
    );

    test('ignores ambiguity below the default threshold of 0.45', () async {
      final service = serviceReplying(
        groqReply(
          '{"isAmbiguous": true, "confidenceScore": 0.44, "ambiguityType": "homonym"}',
        ),
      );

      final result = await service.detectAmbiguity('jaguar');

      expect(result.isAmbiguous, isFalse);
      expect(result.confidenceScore, 0.44);
      expect(result.ambiguityType, 'homonym');
    });

    test('uses the threshold saved in settings', () async {
      SharedPreferences.setMockInitialValues({
        'groqApiKey': 'test-key',
        'ambiguityThreshold': 0.9,
      });
      final service = serviceReplying(
        groqReply(
          '{"isAmbiguous": true, "confidenceScore": 0.8, "ambiguityType": "acronym"}',
        ),
      );

      final result = await service.detectAmbiguity('MIT ranking');

      expect(result.isAmbiguous, isFalse);
      expect(result.confidenceScore, 0.8);
    });

    test('accepts a whole-number confidence score', () async {
      final service = serviceReplying(
        groqReply(
          '{"isAmbiguous": true, "confidenceScore": 1, "ambiguityType": "acronym"}',
        ),
      );

      final result = await service.detectAmbiguity('MIT ranking');

      expect(result.isAmbiguous, isTrue);
      expect(result.confidenceScore, 1.0);
    });

    test('fills in defaults for fields the model leaves out', () async {
      final service = serviceReplying(groqReply('{}'));

      final result = await service.detectAmbiguity('jaguar');

      expect(result.isAmbiguous, isFalse);
      expect(result.confidenceScore, 0.0);
      expect(result.ambiguityType, 'none');
    });

    test('reports a reply that is not JSON as a parsing error', () async {
      final service = serviceReplying(
        groqReply('Sure! The query is ambiguous.'),
      );

      final result = await service.detectAmbiguity('jaguar');

      expect(result.isAmbiguous, isFalse);
      expect(result.ambiguityType, 'parsing_error');
    });

    test(
      'reports a reply that is not a JSON object as a parsing error',
      () async {
        final service = serviceReplying(groqReply('[true, 0.9, "homonym"]'));

        final result = await service.detectAmbiguity('jaguar');

        expect(result.isAmbiguous, isFalse);
        expect(result.ambiguityType, 'parsing_error');
      },
    );

    test('reports fields of the wrong type as a parsing error', () async {
      for (final reply in [
        '{"isAmbiguous": "yes", "confidenceScore": 0.9}',
        '{"isAmbiguous": true, "confidenceScore": "high"}',
        '{"isAmbiguous": true, "confidenceScore": 0.9, "ambiguityType": 3}',
      ]) {
        final service = serviceReplying(groqReply(reply));

        final result = await service.detectAmbiguity('jaguar');

        expect(result.isAmbiguous, isFalse, reason: reply);
        expect(result.ambiguityType, 'parsing_error', reason: reply);
      }
    });

    test('reports a message without text as a parsing error', () async {
      final service = serviceReplying(
        http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {'role': 'assistant', 'content': null},
              },
            ],
          }),
          200,
        ),
      );

      final result = await service.detectAmbiguity('jaguar');

      expect(result.ambiguityType, 'parsing_error');
    });

    test('reports a failed request as an API error', () async {
      final service = serviceReplying(
        http.Response('{"error": "bad key"}', 401),
      );

      final result = await service.detectAmbiguity('jaguar');

      expect(result.isAmbiguous, isFalse);
      expect(result.ambiguityType, 'api_error');
    });

    test('reports a network failure as a service error', () async {
      final service = DeterminerAgentService(
        client: MockClient((_) async => throw const SocketException('offline')),
      );

      final result = await service.detectAmbiguity('jaguar');

      expect(result.isAmbiguous, isFalse);
      expect(result.ambiguityType, 'service_error');
    });

    test('reports an unexpected response shape as a service error', () async {
      final service = serviceReplying(
        http.Response('{"unexpected": true}', 200),
      );

      final result = await service.detectAmbiguity('jaguar');

      expect(result.ambiguityType, 'service_error');
    });

    test('uses the default http client when none is injected', () async {
      // runWithClient hands this client to the top-level http functions,
      // which is what the app uses, as it never passes a client.
      final result = await http.runWithClient(
        () => DeterminerAgentService().detectAmbiguity('jaguar'),
        () => MockClient((request) async {
          requests.add(request);
          return groqReply(
            '{"isAmbiguous": true, "confidenceScore": 0.9, "ambiguityType": "homonym"}',
          );
        }),
      );

      expect(
        requests.single.url,
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
      );
      expect(requests.single.headers['Authorization'], 'Bearer test-key');
      expect(result.isAmbiguous, isTrue);
      expect(result.ambiguityType, 'homonym');
    });
  });
}
