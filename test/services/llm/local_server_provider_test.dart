import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/local_server_provider.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/l10n.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

http.Response _completion(String text) => _json({
  'choices': [
    {
      'message': {'role': 'assistant', 'content': text},
    },
  ],
});

Matcher _failsWith(String fragment) => throwsA(
  isA<SummarizationException>().having(
    (e) => e.message,
    'message',
    contains(fragment),
  ),
);

void main() {
  group('tryNormalizeEndpoint', () {
    String? normalize(String value) =>
        LocalServerProvider.tryNormalizeEndpoint(value)?.toString();

    test('adds http:// when the scheme is missing', () {
      expect(normalize('192.168.1.10:11434'), 'http://192.168.1.10:11434');
    });

    test('drops trailing slashes and OpenAI or Ollama API paths', () {
      expect(normalize('http://10.0.2.2:1234/v1/'), 'http://10.0.2.2:1234');
      expect(
        normalize('http://host:8080/v1/chat/completions'),
        'http://host:8080',
      );
      expect(normalize('http://host:11434/api/tags'), 'http://host:11434');
      expect(normalize('https://example.com/v1/models'), 'https://example.com');
    });

    test('keeps a reverse-proxy prefix', () {
      expect(normalize('https://box.lan/ollama/v1'), 'https://box.lan/ollama');
    });

    test('rejects empty and non-http addresses', () {
      expect(normalize(''), isNull);
      expect(normalize('   '), isNull);
      expect(normalize('ftp://host:21'), isNull);
    });
  });

  group('listModels', () {
    test('reads the OpenAI /v1/models list (LM Studio, llama.cpp)', () async {
      final requested = <String>[];
      final provider = LocalServerProvider(
        endpoint: 'http://192.168.1.5:1234/v1',
        model: '',
        client: MockClient((request) async {
          requested.add(request.url.toString());
          return _json({
            'object': 'list',
            'data': [
              {'id': 'llama-3.2-1b-instruct'},
              {'id': 'qwen2.5-7b-instruct'},
            ],
          });
        }),
      );

      expect(await provider.listModels(), [
        'llama-3.2-1b-instruct',
        'qwen2.5-7b-instruct',
      ]);
      expect(requested, ['http://192.168.1.5:1234/v1/models']);
    });

    test('falls back to Ollama /api/tags', () async {
      final requested = <String>[];
      final provider = LocalServerProvider(
        endpoint: 'http://192.168.1.5:11434',
        model: '',
        client: MockClient((request) async {
          requested.add(request.url.path);
          if (request.url.path == '/v1/models') {
            return http.Response('404 page not found', 404);
          }
          return _json({
            'models': [
              {'name': 'llama3.2:1b'},
              {'name': 'phi3:mini'},
            ],
          });
        }),
      );

      expect(await provider.listModels(), ['llama3.2:1b', 'phi3:mini']);
      expect(requested, ['/v1/models', '/api/tags']);
    });

    test('sends the API key and explains a refusal', () async {
      String? auth;
      final provider = LocalServerProvider(
        endpoint: 'http://host:1234',
        model: '',
        apiKey: 'secret-token',
        client: MockClient((request) async {
          auth = request.headers['Authorization'];
          return http.Response('unauthorized', 401);
        }),
      );

      await expectLater(provider.listModels(), _failsWith('Check the API key'));
      expect(auth, 'Bearer secret-token');
    });

    test('explains an unreachable server', () async {
      final provider = LocalServerProvider(
        endpoint: 'http://10.0.0.9:11434',
        model: '',
        client: MockClient(
          (_) async => throw http.ClientException('Connection refused'),
        ),
      );

      await expectLater(
        provider.listModels(),
        _failsWith('Could not reach the local server at http://10.0.0.9:11434'),
      );
    });

    test(
      'explains a TLS failure, as https:// to a plain HTTP server gives',
      () async {
        final provider = LocalServerProvider(
          endpoint: 'https://10.0.0.9:11434',
          model: '',
          client: MockClient(
            (_) async => throw const HandshakeException('WRONG_VERSION_NUMBER'),
          ),
        );

        await expectLater(
          provider.listModels(),
          _failsWith('try http:// instead of https://'),
        );
      },
    );

    test('gives up after the connect timeout', () async {
      final provider = LocalServerProvider(
        endpoint: 'http://10.0.0.9:11434',
        model: '',
        connectTimeout: const Duration(milliseconds: 20),
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(seconds: 2));
          return _json({'data': <dynamic>[]});
        }),
      );

      await expectLater(provider.listModels(), _failsWith('did not answer'));
    });

    test('rejects a server that is not an LLM server', () async {
      final provider = LocalServerProvider(
        endpoint: 'http://router.lan',
        model: '',
        client: MockClient((_) async => http.Response('<html></html>', 200)),
      );

      await expectLater(
        provider.listModels(),
        _failsWith('not with a model list'),
      );
    });

    test('rejects an invalid address without sending anything', () async {
      var calls = 0;
      final provider = LocalServerProvider(
        endpoint: 'ftp://nope',
        model: '',
        client: MockClient((_) async {
          calls++;
          return _json({});
        }),
      );

      await expectLater(
        provider.listModels(),
        _failsWith('not a valid server'),
      );
      expect(calls, 0);
    });
  });

  group('testConnection', () {
    MockClient serverWith(List<String> models) => MockClient(
      (_) async => _json({
        'data': [
          for (final m in models) {'id': m},
        ],
      }),
    );

    test('succeeds and lists the models', () async {
      final result = await LocalServerProvider(
        endpoint: 'http://host:1234',
        model: 'a',
        client: serverWith(['a', 'b']),
      ).testConnection();

      expect(result.success, isTrue);
      expect(result.models, ['a', 'b']);
      expect(result.message, contains('2 models available'));
    });

    test('accepts an Ollama model named without its :latest tag', () async {
      final result = await LocalServerProvider(
        endpoint: 'http://host:11434',
        model: 'llama3.2',
        client: serverWith(['llama3.2:latest', 'phi3:mini']),
      ).testConnection();

      expect(result.success, isTrue);
    });

    test('an untagged name does not match other tags', () async {
      final result = await LocalServerProvider(
        endpoint: 'http://host:11434',
        model: 'llama3.2',
        client: serverWith(['llama3.2:1b']),
      ).testConnection();

      expect(result.success, isFalse);
      expect(result.message, contains('no model named "llama3.2"'));
    });

    test('flags a configured model the server does not have', () async {
      final result = await LocalServerProvider(
        endpoint: 'http://host:1234',
        model: 'missing',
        client: serverWith(['a']),
      ).testConnection();

      expect(result.success, isFalse);
      expect(result.models, ['a']);
      expect(result.message, contains('no model named "missing"'));
    });

    test('reports a TLS failure instead of throwing', () async {
      final result = await LocalServerProvider(
        endpoint: 'https://host:11434',
        model: '',
        client: MockClient(
          (_) async => throw const HandshakeException('handshake failed'),
        ),
      ).testConnection();

      expect(result.success, isFalse);
      expect(result.message, contains('try http://'));
    });

    test('reports an unexpected error instead of throwing', () async {
      final result = await LocalServerProvider(
        endpoint: 'http://host:11434',
        model: '',
        client: MockClient((_) async => throw StateError('client closed')),
      ).testConnection();

      expect(result.success, isFalse);
      expect(result.message, contains('client closed'));
    });

    test('reports failures instead of throwing', () async {
      final result = await LocalServerProvider(
        endpoint: '',
        model: '',
        client: serverWith(['a']),
      ).testConnection();

      expect(result.success, isFalse);
      expect(result.message, contains('Enter the local server address'));
    });
  });

  group('summarize', () {
    test('posts an OpenAI chat completion and returns the reply', () async {
      late http.Request sent;
      final provider = LocalServerProvider(
        endpoint: 'http://192.168.1.5:11434/',
        model: 'llama3.2:1b',
        client: MockClient((request) async {
          sent = request;
          return _completion('Local summary.');
        }),
      );

      final summary = await provider.summarize(content: 'page', query: 'q');

      expect(summary, 'Local summary.');
      expect(sent.method, 'POST');
      expect(
        sent.url.toString(),
        'http://192.168.1.5:11434/v1/chat/completions',
      );
      expect(sent.headers.containsKey('Authorization'), isFalse);
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['model'], 'llama3.2:1b');
      expect(body['stream'], isFalse);
      final messages = (body['messages'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      expect(messages.first['content'], SummarizationPrompt.system);
      expect(messages.last['content'], 'Query: q\nContent: page');
    });

    test('complete sends any prompt with its own limits', () async {
      late http.Request sent;
      final provider = LocalServerProvider(
        endpoint: 'http://192.168.1.5:11434',
        model: 'llama3.2:1b',
        client: MockClient((request) async {
          sent = request;
          return _completion('<think>hm</think>1. Why?\n2. How?');
        }),
      );

      final reply = await provider.complete(
        system: 'Suggest questions.',
        user: 'Query: q',
        maxTokens: 120,
      );

      expect(reply, '1. Why?\n2. How?');
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['max_tokens'], 120);
      expect(body['temperature'], 0.7);
      expect(body['messages'], [
        {'role': 'system', 'content': 'Suggest questions.'},
        {'role': 'user', 'content': 'Query: q'},
      ]);
    });

    test('drops <think> reasoning from the reply', () async {
      final provider = LocalServerProvider(
        endpoint: 'http://host:1234',
        model: 'qwen3',
        client: MockClient(
          (_) async =>
              _completion('<think>\nLet me see.\n</think>\n\nThe answer.'),
        ),
      );

      expect(await provider.summarize(content: 'c', query: 'q'), 'The answer.');
    });

    test('asks for a model before sending anything', () async {
      var calls = 0;
      final provider = LocalServerProvider(
        endpoint: 'http://host:1234',
        model: ' ',
        client: MockClient((_) async {
          calls++;
          return _completion('x');
        }),
      );

      await expectLater(
        provider.summarize(content: 'c', query: 'q'),
        _failsWith('Choose a model'),
      );
      expect(calls, 0);
    });

    test('passes on the server explanation for a missing model', () async {
      final provider = LocalServerProvider(
        endpoint: 'http://host:11434',
        model: 'llama9',
        client: MockClient(
          (_) async => _json({
            'error': {
              'message': 'model "llama9" not found, try pulling it first',
            },
          }, 404),
        ),
      );

      await expectLater(
        provider.summarize(content: 'c', query: 'q'),
        _failsWith('could not run model "llama9": model "llama9" not found'),
      );
    });

    test('reports server errors with the status code', () async {
      final provider = LocalServerProvider(
        endpoint: 'http://host:8080',
        model: 'm',
        client: MockClient((_) async => _json({'error': 'out of memory'}, 500)),
      );

      await expectLater(
        provider.summarize(content: 'c', query: 'q'),
        _failsWith('HTTP 500): out of memory'),
      );
    });

    test('gives up after the request timeout', () async {
      final provider = LocalServerProvider(
        endpoint: 'http://host:8080',
        model: 'm',
        requestTimeout: const Duration(milliseconds: 20),
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(seconds: 2));
          return _completion('late');
        }),
      );

      await expectLater(
        provider.summarize(content: 'c', query: 'q'),
        _failsWith('did not answer within'),
      );
    });

    test('rejects an empty reply', () async {
      final provider = LocalServerProvider(
        endpoint: 'http://host:8080',
        model: 'm',
        client: MockClient((_) async => _completion('<think>hmm</think>')),
      );

      await expectLater(
        provider.summarize(content: 'c', query: 'q'),
        _failsWith('empty summary'),
      );
    });
  });

  test('id separates servers and models for the summary cache', () {
    final a = LocalServerProvider(endpoint: 'host:1234/v1', model: 'a');
    final b = LocalServerProvider(endpoint: 'http://host:1234', model: 'b');

    expect(a.id, 'server:http://host:1234:a');
    expect(b.id, 'server:http://host:1234:b');
    expect(a.displayName, 'Local server');
  });

  group('in the app language', () {
    MockClient serverWith(List<String> models) => MockClient(
      (_) async => _json({
        'data': [
          for (final m in models) {'id': m},
        ],
      }),
    );

    test('reports a connection in French, with the right plural', () async {
      useLocale('fr');
      Future<String> testWith(List<String> models) async =>
          (await LocalServerProvider(
            endpoint: 'http://host:1234',
            model: '',
            client: serverWith(models),
          ).testConnection()).message;

      expect(
        await testWith(['a']),
        'Connecté à http://host:1234 (1 modèle disponible).',
      );
      expect(
        await testWith(['a', 'b']),
        'Connecté à http://host:1234 (2 modèles disponibles).',
      );
    });

    test('explains an unreachable server in Spanish', () async {
      useLocale('es');
      final provider = LocalServerProvider(
        endpoint: 'http://10.0.0.9:11434',
        model: 'm',
        client: MockClient((_) async => throw const SocketException('down')),
      );

      await expectLater(
        provider.listModels(),
        _failsWith(
          'No se pudo conectar con el servidor local en http://10.0.0.9:11434',
        ),
      );
    });

    test('names the timeout in Hindi', () async {
      useLocale('hi');
      final provider = LocalServerProvider(
        endpoint: 'http://10.0.0.9:11434',
        model: '',
        connectTimeout: const Duration(seconds: 8),
        client: MockClient((_) async => throw TimeoutException('slow')),
      );

      await expectLater(
        provider.listModels(),
        _failsWith('http://10.0.0.9:11434 ने 8 सेकंड के अंदर जवाब नहीं दिया।'),
      );
    });

    test('rejects an address in French', () async {
      useLocale('fr');
      final result = await LocalServerProvider(
        endpoint: 'ftp://nope',
        model: '',
        client: serverWith(['a']),
      ).testConnection();

      expect(result.message, startsWith('«\u00A0ftp://nope\u00A0» n\'est pas'));
    });
  });
}
