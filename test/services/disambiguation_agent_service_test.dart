import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/ambiguity_detection_model.dart';
import 'package:freelexity/services/disambiguation_agent_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n.dart';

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

AmbiguityDetectionResult ambiguous(
  String query, {
  String type = 'named_entity',
}) {
  return AmbiguityDetectionResult(
    isAmbiguous: true,
    confidenceScore: 0.9,
    ambiguityType: type,
    originalQuery: query,
  );
}

const searchResults = [
  {
    'title': 'Jaguar - Wikipedia',
    'description': 'The big cat',
    'url': 'https://en.wikipedia.org/wiki/Jaguar',
  },
  {
    'title': 'Jaguar Cars',
    'description': 'Luxury cars',
    'url': 'https://www.jaguar.com',
  },
  {
    'title': 'Jacksonville Jaguars',
    'description': 'NFL team',
    'url': 'https://www.jaguars.com',
  },
  {
    'title': 'Fourth result',
    'description': 'Should not be sent',
    'url': 'https://fourth.example',
  },
];

void main() {
  late List<http.Request> requests;

  /// A service whose client records each request and answers with [reply].
  DisambiguationAgentService serviceReplying(http.Response reply) {
    return DisambiguationAgentService(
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

  group('DisambiguationAgentService.generateOptions', () {
    test(
      'returns nothing for an unambiguous query without calling the API',
      () async {
        final service = serviceReplying(groqReply('[]'));

        final options = await service.generateOptions(
          const AmbiguityDetectionResult(
            isAmbiguous: false,
            confidenceScore: 0.1,
            ambiguityType: 'none',
            originalQuery: 'jaguar',
          ),
          searchResults,
        );

        expect(options, isEmpty);
        expect(requests, isEmpty);
      },
    );

    test('returns nothing when there is no Groq key', () async {
      SharedPreferences.setMockInitialValues({});
      final service = serviceReplying(groqReply('[]'));

      expect(
        await service.generateOptions(ambiguous('jaguar'), searchResults),
        isEmpty,
      );
      expect(requests, isEmpty);
    });

    test(
      'sends the query, its ambiguity type and the top three results',
      () async {
        final service = serviceReplying(groqReply('[]'));

        await service.generateOptions(
          ambiguous('jaguar', type: 'homonym'),
          searchResults,
        );

        expect(requests, hasLength(1));
        final request = requests.single;
        expect(request.method, 'POST');
        expect(
          request.url,
          Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        );
        expect(request.headers['Authorization'], 'Bearer test-key');

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['model'], 'llama-3.3-70b-versatile');
        expect(body['max_tokens'], 1000);
        expect(body['temperature'], 0.7);
        final messages = (body['messages'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
        expect(
          messages.first['content'],
          contains('ambiguous query of type: "homonym"'),
        );
        final userMessage = messages.last['content'] as String;
        expect(userMessage, contains('Query: jaguar'));
        expect(userMessage, contains('Title: Jaguar - Wikipedia'));
        expect(userMessage, contains('Description: Luxury cars'));
        expect(userMessage, contains('URL: https://www.jaguars.com'));
        expect(userMessage, isNot(contains('Fourth result')));
      },
    );

    test('turns the model\'s JSON list into options', () async {
      final service = serviceReplying(
        groqReply('''
        [
          {"displayText": "Jaguar (animal)", "description": "The big cat",
           "context": "wildlife", "enhancedQuery": "jaguar animal"},
          {"displayText": "Jaguar Cars", "description": "The car maker",
           "context": "automotive", "enhancedQuery": "Jaguar car brand"}
        ]
      '''),
      );

      final options = await service.generateOptions(
        ambiguous('jaguar'),
        searchResults,
      );

      expect(options.map((o) => o.displayText), [
        'Jaguar (animal)',
        'Jaguar Cars',
      ]);
      expect(options.first.description, 'The big cat');
      expect(options.first.context, 'wildlife');
      expect(options.last.enhancedQuery, 'Jaguar car brand');
      expect(options.first.id, isNot(options.last.id));
      expect(options.first.id, isNotEmpty);
    });

    test('decodes the reply as UTF-8 when the server names no charset', () async {
      // Groq answers with a bare "application/json" content type. package:http
      // decodes that as latin1 unless the bytes are decoded explicitly.
      final body = jsonEncode({
        'choices': [
          {
            'message': {
              'content': jsonEncode([
                {
                  'displayText': 'Zürich weather',
                  'enhancedQuery': 'weather in Zürich – Switzerland',
                },
              ]),
            },
          },
        ],
      });
      final service = serviceReplying(
        http.Response.bytes(
          utf8.encode(body),
          200,
          headers: {'content-type': 'application/json'},
        ),
      );

      final options = await service.generateOptions(
        ambiguous('weather in zurich'),
        searchResults,
      );

      expect(options.single.displayText, 'Zürich weather');
      expect(options.single.enhancedQuery, 'weather in Zürich – Switzerland');
    });

    test('fills in defaults for fields the model leaves out', () async {
      final service = serviceReplying(groqReply('[{}]'));

      final options = await service.generateOptions(
        ambiguous('jaguar'),
        searchResults,
      );

      expect(options, hasLength(1));
      expect(options.single.displayText, 'Unknown option');
      expect(options.single.description, '');
      expect(options.single.context, '');
      expect(options.single.enhancedQuery, 'jaguar');
    });

    test('returns nothing when the reply is not a JSON list', () async {
      final service = serviceReplying(groqReply('{"displayText": "Jaguar"}'));

      expect(
        await service.generateOptions(ambiguous('jaguar'), searchResults),
        isEmpty,
      );
    });

    test('returns nothing when the reply is not JSON at all', () async {
      final service = serviceReplying(groqReply('Here are some options: ...'));

      expect(
        await service.generateOptions(ambiguous('jaguar'), searchResults),
        isEmpty,
      );
    });

    test('returns nothing when an option is not a JSON object', () async {
      final service = serviceReplying(
        groqReply('[{"displayText": "Jaguar (animal)"}, "Jaguar Cars"]'),
      );

      expect(
        await service.generateOptions(ambiguous('jaguar'), searchResults),
        isEmpty,
      );
    });

    test('returns nothing when a field of an option is not a string', () async {
      for (final field in [
        'displayText',
        'description',
        'context',
        'enhancedQuery',
      ]) {
        final service = serviceReplying(
          groqReply(
            jsonEncode([
              {'displayText': 'Jaguar (animal)', field: 7},
            ]),
          ),
        );

        expect(
          await service.generateOptions(ambiguous('jaguar'), searchResults),
          isEmpty,
          reason: field,
        );
      }
    });

    test('returns nothing when the message has no text', () async {
      final service = serviceReplying(
        http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {'role': 'assistant'},
              },
            ],
          }),
          200,
        ),
      );

      expect(
        await service.generateOptions(ambiguous('jaguar'), searchResults),
        isEmpty,
      );
    });

    test(
      'returns nothing for a response that is not a chat completion',
      () async {
        final service = serviceReplying(http.Response('{"choices": []}', 200));

        expect(
          await service.generateOptions(ambiguous('jaguar'), searchResults),
          isEmpty,
        );
      },
    );

    test('returns nothing when the request fails', () async {
      final service = serviceReplying(http.Response('rate limited', 429));

      expect(
        await service.generateOptions(ambiguous('jaguar'), searchResults),
        isEmpty,
      );
    });

    test('returns nothing on a network error', () async {
      final service = DisambiguationAgentService(
        client: MockClient((_) async => throw const SocketException('offline')),
      );

      expect(
        await service.generateOptions(ambiguous('jaguar'), searchResults),
        isEmpty,
      );
    });

    test('uses the default http client when none is injected', () async {
      // runWithClient hands this client to the top-level http functions,
      // which is what the app uses, as it never passes a client.
      final options = await http.runWithClient(
        () => DisambiguationAgentService().generateOptions(
          ambiguous('jaguar'),
          searchResults,
        ),
        () => MockClient((request) async {
          requests.add(request);
          return groqReply(
            jsonEncode([
              {
                'displayText': 'Jaguar Cars',
                'enhancedQuery': 'Jaguar car brand',
              },
            ]),
          );
        }),
      );

      expect(
        requests.single.url,
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
      );
      expect(options.single.displayText, 'Jaguar Cars');
    });
  });

  group('DisambiguationAgentService.generateOptions for "Trapti Sharma"', () {
    const query = 'trapti sharma';

    test('offers the two fixed profiles without a Groq key', () async {
      SharedPreferences.setMockInitialValues({});
      final service = serviceReplying(groqReply('[]'));

      final options = await service.generateOptions(
        ambiguous(query),
        searchResults,
      );

      expect(options.map((o) => o.displayText), [
        'Dr. Trapti Sharma - VIT Bhopal (PHD)',
        'Trapti Sharma - Senior System Engineer',
      ]);
      expect(
        options.first.enhancedQuery,
        'Dr. Trapti Sharma VIT Bhopal professor PhD',
      );
      expect(requests, isEmpty);
    });

    test(
      'adds up to three new profiles from the API, skipping duplicates',
      () async {
        final service = serviceReplying(
          groqReply(
            jsonEncode([
              {'displayText': 'Trapti Sharma - Professor at VIT'},
              {'displayText': 'Trapti Sharma - LinkedIn Profile'},
              {
                'displayText': 'Trapti Sharma - Cardiologist',
                'enhancedQuery': 'Trapti Sharma cardiologist',
              },
              {'displayText': 'Trapti Sharma - Journalist'},
              {'displayText': 'Trapti Sharma - Architect'},
              {'displayText': 'Trapti Sharma - One too many'},
            ]),
          ),
        );

        final options = await service.generateOptions(
          ambiguous(query),
          searchResults,
        );

        expect(options.map((o) => o.displayText), [
          'Dr. Trapti Sharma - VIT Bhopal (PHD)',
          'Trapti Sharma - Senior System Engineer',
          'Trapti Sharma - Cardiologist',
          'Trapti Sharma - Journalist',
          'Trapti Sharma - Architect',
        ]);
        expect(options[2].enhancedQuery, 'Trapti Sharma cardiologist');
        expect(options[3].enhancedQuery, query);

        final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
        final messages = (body['messages'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
        expect(
          messages.first['content'],
          contains('a person named "Trapti Sharma"'),
        );
        expect(messages.last['content'], contains('Title: Jaguar Cars'));
      },
    );

    test(
      'decodes extra profiles as UTF-8 when the server names no charset',
      () async {
        final body = jsonEncode({
          'choices': [
            {
              'message': {
                'content': jsonEncode([
                  {'displayText': 'Trapti Sharma – Café owner'},
                ]),
              },
            },
          ],
        });
        final service = serviceReplying(
          http.Response.bytes(
            utf8.encode(body),
            200,
            headers: {'content-type': 'application/json'},
          ),
        );

        final options = await service.generateOptions(
          ambiguous(query),
          searchResults,
        );

        expect(options.last.displayText, 'Trapti Sharma – Café owner');
      },
    );

    test('keeps the fixed profiles when the API call fails', () async {
      final service = serviceReplying(http.Response('oops', 500));

      final options = await service.generateOptions(
        ambiguous(query),
        searchResults,
      );

      expect(options, hasLength(2));
      expect(requests, hasLength(1));
    });

    test('keeps the fixed profiles when the reply is not JSON', () async {
      final service = serviceReplying(groqReply('not json'));

      expect(
        await service.generateOptions(ambiguous(query), searchResults),
        hasLength(2),
      );
    });

    test(
      'keeps the fixed profiles when an extra profile is malformed',
      () async {
        final service = serviceReplying(
          groqReply(
            jsonEncode([
              {'displayText': 'Trapti Sharma - Cardiologist'},
              {'displayText': 42},
            ]),
          ),
        );

        final options = await service.generateOptions(
          ambiguous(query),
          searchResults,
        );

        expect(options.map((o) => o.displayText), [
          'Dr. Trapti Sharma - VIT Bhopal (PHD)',
          'Trapti Sharma - Senior System Engineer',
        ]);
      },
    );

    test('keeps the fixed profiles on a network error', () async {
      final service = DisambiguationAgentService(
        client: MockClient((_) async => throw const SocketException('offline')),
      );

      expect(
        await service.generateOptions(ambiguous(query), searchResults),
        hasLength(2),
      );
    });

    test(
      'asks the default http client for extra profiles when none is injected',
      () async {
        final options = await http.runWithClient(
          () => DisambiguationAgentService().generateOptions(
            ambiguous(query),
            searchResults,
          ),
          () => MockClient((request) async {
            requests.add(request);
            return groqReply(
              jsonEncode([
                {'displayText': 'Trapti Sharma - Architect'},
              ]),
            );
          }),
        );

        expect(requests, hasLength(1));
        expect(
          options.map((o) => o.displayText),
          contains('Trapti Sharma - Architect'),
        );
      },
    );
  });

  test('names an option without a name in the app language', () async {
    useLocale('fr');
    final service = serviceReplying(groqReply('[{}]'));

    final options = await service.generateOptions(
      ambiguous('jaguar'),
      searchResults,
    );

    expect(options.single.displayText, 'Option inconnue');
  });
}
