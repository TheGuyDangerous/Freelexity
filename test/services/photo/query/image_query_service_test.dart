import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/query/image_query_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/photo/image_query.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test(
    'sends the image to the Groq vision model and returns its query',
    () async {
      late http.Request sent;
      final service = ImageQueryService(
        client: MockClient((request) async {
          sent = request;
          return modelAnswer('Eiffel Tower opening hours');
        }),
      );

      final query = await service.describe(photoBytes, mimeType: 'image/png');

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
        'url': 'data:image/png;base64,${base64Encode(photoBytes)}',
      });
    },
  );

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
        return modelAnswer('query');
      }),
    );

    await service.describe(photoBytes);

    expect(sent.url, ImageQueryService.endpoint);
  });

  test('rejects an empty or malformed answer', () async {
    for (final response in [
      modelAnswer('   '),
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
      final service = queryServiceAnswering(response);
      await expectQueryError(service, contains('Could not find anything'));
    }
  });
}
