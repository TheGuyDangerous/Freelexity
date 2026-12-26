import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/query/image_query_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/photo/image_query.dart';
import '../../../helpers/l10n/l10n.dart';

const server = {
  'summarizationProvider': 'localServer',
  'localServerEndpoint': 'http://192.168.1.10:11434',
  'localServerModel': 'llava:7b',
};

void main() {
  test('asks the local server picked for summaries', () async {
    SharedPreferences.setMockInitialValues(server);
    late http.Request sent;
    final service = ImageQueryService(
      client: MockClient((request) async {
        sent = request;
        return modelAnswer('"Eiffel Tower at night"');
      }),
    );

    expect(await service.canDescribe(), isTrue);
    expect(await service.describe(photoBytes), 'Eiffel Tower at night');

    expect(
      sent.url.toString(),
      'http://192.168.1.10:11434/v1/chat/completions',
    );
    expect(sent.headers.containsKey('Authorization'), isFalse);
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body['model'], 'llava:7b');
    expect(body['max_tokens'], 60);
    expect(body.containsKey('reasoning_effort'), isFalse, reason: 'Groq only');
    final content =
        ((body['messages'] as List<dynamic>).first
                as Map<String, dynamic>)['content']
            as List<dynamic>;
    expect((content[1] as Map<String, dynamic>)['type'], 'image_url');
  });

  test('says when the local model cannot read images', () async {
    SharedPreferences.setMockInitialValues(server);
    useLocale('es');
    final service = queryServiceAnswering(
      http.Response('{"error":"model does not support images"}', 400),
    );

    await expectQueryError(
      service,
      stringsFor('es').photoSearchLocalFailed('llava:7b'),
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
        return modelAnswer('query');
      }),
    );

    await service.describe(photoBytes);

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
}
