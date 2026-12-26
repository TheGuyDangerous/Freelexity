import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/image_query_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n.dart';

http.Response _groqAnswer(String content) => http.Response(
  jsonEncode({
    'choices': [
      {
        'message': {'role': 'assistant', 'content': content},
      },
    ],
  }),
  200,
  headers: {'content-type': 'application/json'},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final image = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

  setUp(() {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  group('ImageQueryService.describe', () {
    test(
      'sends the image to the Groq vision model and returns its query',
      () async {
        late http.Request sent;
        final service = ImageQueryService(
          client: MockClient((request) async {
            sent = request;
            return _groqAnswer('Eiffel Tower opening hours');
          }),
        );

        final query = await service.describe(image, mimeType: 'image/png');

        expect(query, 'Eiffel Tower opening hours');
        expect(sent.method, 'POST');
        expect(sent.url, ImageQueryService.endpoint);
        expect(sent.headers['Authorization'], 'Bearer test-key');
        final body = jsonDecode(sent.body) as Map<String, dynamic>;
        expect(body['model'], ImageQueryService.defaultModel);
        final messages = (body['messages'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
        final content = (messages[0]['content'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
        expect(content[0]['type'], 'text');
        expect(content[1]['type'], 'image_url');
        expect(content[1]['image_url'], {
          'url': 'data:image/png;base64,${base64Encode(image)}',
        });
      },
    );

    test('throws MissingGroqApiKeyException without calling Groq', () async {
      SharedPreferences.setMockInitialValues({'groqApiKey': '  '});
      var calls = 0;
      final service = ImageQueryService(
        client: MockClient((_) async {
          calls++;
          return _groqAnswer('unused');
        }),
      );

      expect(await service.hasApiKey(), isFalse);
      await expectLater(
        service.describe(image),
        throwsA(isA<MissingGroqApiKeyException>()),
      );
      expect(calls, 0);
    });

    group('without a Groq key', () {
      const server = {
        'summarizationProvider': 'localServer',
        'localServerEndpoint': 'http://192.168.1.10:11434',
        'localServerModel': 'llava:7b',
      };

      test('asks the local server picked for summaries', () async {
        SharedPreferences.setMockInitialValues(server);
        late http.Request sent;
        final service = ImageQueryService(
          client: MockClient((request) async {
            sent = request;
            return _groqAnswer('"Eiffel Tower at night"');
          }),
        );

        expect(await service.canDescribe(), isTrue);
        expect(await service.describe(image), 'Eiffel Tower at night');

        expect(
          sent.url.toString(),
          'http://192.168.1.10:11434/v1/chat/completions',
        );
        expect(sent.headers.containsKey('Authorization'), isFalse);
        final body = jsonDecode(sent.body) as Map<String, dynamic>;
        expect(body['model'], 'llava:7b');
        expect(body['max_tokens'], 60);
        expect(
          body.containsKey('reasoning_effort'),
          isFalse,
          reason: 'Groq only',
        );
        final content =
            ((body['messages'] as List<dynamic>).first
                    as Map<String, dynamic>)['content']
                as List<dynamic>;
        expect((content[1] as Map<String, dynamic>)['type'], 'image_url');
      });

      test('says when the local model cannot read images', () async {
        SharedPreferences.setMockInitialValues(server);
        useLocale('es');
        final service = ImageQueryService(
          client: MockClient(
            (_) async =>
                http.Response('{"error":"model does not support images"}', 400),
          ),
        );

        await expectLater(
          service.describe(image),
          throwsA(
            isA<ImageQueryException>().having(
              (e) => e.message,
              'message',
              stringsFor('es').photoSearchLocalFailed('llava:7b'),
            ),
          ),
        );
      });

      test('sends the server key when there is one', () async {
        SharedPreferences.setMockInitialValues({
          ...server,
          'localServerApiKey': 'lm-studio',
        });
        late http.Request sent;
        final service = ImageQueryService(
          client: MockClient((request) async {
            sent = request;
            return _groqAnswer('query');
          }),
        );

        await service.describe(image);

        expect(sent.headers['Authorization'], 'Bearer lm-studio');
      });

      test('has nothing to ask with Groq or on-device summaries', () async {
        for (final provider in ['groq', 'onDevice']) {
          SharedPreferences.setMockInitialValues({
            ...server,
            'summarizationProvider': provider,
          });
          final service = ImageQueryService(
            client: MockClient((_) async => fail('nothing to call')),
          );

          expect(await service.canDescribe(), isFalse, reason: provider);
        }
      });
    });

    test('prefers Groq with a key, also with a local server', () async {
      SharedPreferences.setMockInitialValues({
        'groqApiKey': 'test-key',
        'summarizationProvider': 'localServer',
        'localServerEndpoint': 'http://192.168.1.10:11434',
        'localServerModel': 'llava:7b',
      });
      late http.Request sent;
      final service = ImageQueryService(
        client: MockClient((request) async {
          sent = request;
          return _groqAnswer('query');
        }),
      );

      await service.describe(image);

      expect(sent.url, ImageQueryService.endpoint);
    });

    test('reports a key with hasApiKey', () async {
      final service = ImageQueryService(
        client: MockClient((_) async {
          fail('hasApiKey must not call Groq');
        }),
      );
      expect(await service.hasApiKey(), isTrue);
    });

    test('reads the key through readApiKey when one is given', () async {
      late http.Request sent;
      final service = ImageQueryService(
        readApiKey: () async => 'other-key',
        client: MockClient((request) async {
          sent = request;
          return _groqAnswer('a cat');
        }),
      );

      await service.describe(image);

      expect(sent.headers['Authorization'], 'Bearer other-key');
    });

    for (final (status, message) in [
      (401, 'Groq rejected your API key. Check it in Settings.'),
      (413, 'That image is too large. Try a smaller one.'),
      (429, 'Groq is rate limiting requests. Try again in a moment.'),
      (500, 'Groq could not read the image (error 500).'),
    ]) {
      test('turns HTTP $status into a message for the user', () async {
        final service = ImageQueryService(
          client: MockClient((_) async => http.Response('{}', status)),
        );

        await expectLater(
          service.describe(image),
          throwsA(
            isA<ImageQueryException>().having(
              (e) => e.message,
              'message',
              message,
            ),
          ),
        );
      });
    }

    test('reports a network failure as an ImageQueryException', () async {
      final service = ImageQueryService(
        client: MockClient((_) async => throw http.ClientException('offline')),
      );

      await expectLater(
        service.describe(image),
        throwsA(
          isA<ImageQueryException>().having(
            (e) => e.message,
            'message',
            contains('Could not reach Groq'),
          ),
        ),
      );
    });

    test('gives up when Groq does not answer in time', () async {
      final neverAnswered = Completer<http.Response>();
      final service = ImageQueryService(
        timeout: const Duration(milliseconds: 20),
        client: MockClient((_) => neverAnswered.future),
      );

      await expectLater(
        service.describe(image),
        throwsA(
          isA<ImageQueryException>().having(
            (e) => e.message,
            'message',
            contains('took too long'),
          ),
        ),
      );
    });

    test('waits 30 seconds for Groq by default', () {
      expect(ImageQueryService().timeout, const Duration(seconds: 30));
    });

    test('rejects an empty or malformed answer', () async {
      for (final response in [
        _groqAnswer('   '),
        http.Response('not json', 200),
        http.Response(jsonEncode({'choices': <dynamic>[]}), 200),
        http.Response(
          jsonEncode({
            'choices': [
              {'message': <String, dynamic>{}},
            ],
          }),
          200,
        ),
        http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {'content': 42},
              },
            ],
          }),
          200,
        ),
      ]) {
        final service = ImageQueryService(
          client: MockClient((_) async => response),
        );
        await expectLater(
          service.describe(image),
          throwsA(
            isA<ImageQueryException>().having(
              (e) => e.message,
              'message',
              contains('Could not find anything'),
            ),
          ),
        );
      }
    });
  });

  group('ImageQueryService.cleanQuery', () {
    test('keeps a plain query as it is', () {
      expect(
        ImageQueryService.cleanQuery('golden retriever puppy care'),
        'golden retriever puppy care',
      );
    });

    test('drops quotes, labels, a trailing full stop and extra lines', () {
      expect(
        ImageQueryService.cleanQuery('"Monstera deliciosa care"'),
        'Monstera deliciosa care',
      );
      expect(
        ImageQueryService.cleanQuery('Query: Sony WH-1000XM5 review.'),
        'Sony WH-1000XM5 review',
      );
      expect(
        ImageQueryService.cleanQuery(
          '\n  Search query: **Golden Gate Bridge history**\nIt shows a bridge.',
        ),
        'Golden Gate Bridge history',
      );
    });

    test('drops reasoning in <think> tags', () {
      expect(
        ImageQueryService.cleanQuery(
          '<think>The photo shows a red panda.\nOk.</think>\nred panda habitat',
        ),
        'red panda habitat',
      );
    });

    test('cuts long answers at a word boundary', () {
      final long = List.filled(60, 'word').join(' ');
      final query = ImageQueryService.cleanQuery(long);

      expect(query.length, lessThanOrEqualTo(ImageQueryService.maxQueryLength));
      expect(query.endsWith('word'), isTrue);
    });
  });

  group('messages in the app language', () {
    for (final (language, status, message) in [
      ('es', 413, 'La imagen es demasiado grande. Prueba con una más pequeña.'),
      ('fr', 500, "Groq n'a pas pu lire l'image (erreur 500)."),
      (
        'hi',
        429,
        'Groq अभी अनुरोध सीमित कर रहा है। थोड़ी देर बाद फिर से कोशिश करें।',
      ),
    ]) {
      test('turns HTTP $status into a $language message', () async {
        useLocale(language);
        final service = ImageQueryService(
          client: MockClient((_) async => http.Response('{}', status)),
        );

        await expectLater(
          service.describe(image),
          throwsA(
            isA<ImageQueryException>().having(
              (e) => e.message,
              'message',
              message,
            ),
          ),
        );
      });
    }
  });
}
