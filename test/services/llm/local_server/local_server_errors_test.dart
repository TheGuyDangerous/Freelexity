import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:http/testing.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/search/json_replies.dart';

void main() {
  test('asks for a model before sending anything', () async {
    var calls = 0;
    final provider = LocalServerProvider(
      endpoint: 'http://host:1234',
      model: ' ',
      client: MockClient((_) async {
        calls++;
        return chatReply('x');
      }),
    );

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      failsWith(contains('Choose a model')),
    );
    expect(calls, 0);
  });

  test('passes on the server explanation for a missing model', () async {
    final provider = LocalServerProvider(
      endpoint: 'http://host:11434',
      model: 'llama9',
      client: MockClient(
        (_) async => jsonReply({
          'error': {
            'message': 'model "llama9" not found, try pulling it first',
          },
        }, 404),
      ),
    );

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      failsWith(
        contains('could not run model "llama9": model "llama9" not found'),
      ),
    );
  });

  test('reports server errors with the status code', () async {
    final provider = LocalServerProvider(
      endpoint: 'http://host:8080',
      model: 'm',
      client: MockClient(
        (_) async => jsonReply({'error': 'out of memory'}, 500),
      ),
    );

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      failsWith(contains('HTTP 500): out of memory')),
    );
  });

  test('gives up after the request timeout', () async {
    final provider = LocalServerProvider(
      endpoint: 'http://host:8080',
      model: 'm',
      requestTimeout: const Duration(milliseconds: 20),
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(seconds: 2));
        return chatReply('late');
      }),
    );

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      failsWith(contains('did not answer within')),
    );
  });

  test('rejects an empty reply', () async {
    final provider = LocalServerProvider(
      endpoint: 'http://host:8080',
      model: 'm',
      client: MockClient((_) async => chatReply('<think>hmm</think>')),
    );

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      failsWith(contains('empty summary')),
    );
  });
}
