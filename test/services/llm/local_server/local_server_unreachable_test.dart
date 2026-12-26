import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/search/json_replies.dart';

void main() {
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
      failsWith(
        contains('Could not reach the local server at http://10.0.0.9:11434'),
      ),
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
        failsWith(contains('try http:// instead of https://')),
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
        return jsonReply({'data': <dynamic>[]});
      }),
    );

    await expectLater(
      provider.listModels(),
      failsWith(contains('did not answer')),
    );
  });

  test('rejects a server that is not an LLM server', () async {
    final provider = LocalServerProvider(
      endpoint: 'http://router.lan',
      model: '',
      client: MockClient((_) async => http.Response('<html></html>', 200)),
    );

    await expectLater(
      provider.listModels(),
      failsWith(contains('not with a model list')),
    );
  });

  test('rejects an invalid address without sending anything', () async {
    var calls = 0;
    final provider = LocalServerProvider(
      endpoint: 'ftp://nope',
      model: '',
      client: MockClient((_) async {
        calls++;
        return jsonReply({});
      }),
    );

    await expectLater(
      provider.listModels(),
      failsWith(contains('not a valid server')),
    );
    expect(calls, 0);
  });
}
