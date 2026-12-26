import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/search/json_replies.dart';

void main() {
  test('reads the OpenAI /v1/models list (LM Studio, llama.cpp)', () async {
    final requested = <String>[];
    final provider = LocalServerProvider(
      endpoint: 'http://192.168.1.5:1234/v1',
      model: '',
      client: MockClient((request) async {
        requested.add(request.url.toString());
        return jsonReply({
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
        return jsonReply({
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

    await expectLater(
      provider.listModels(),
      failsWith(contains('Check the API key')),
    );
    expect(auth, 'Bearer secret-token');
  });
}
