import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/groq/groq_api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../helpers/search/json_replies.dart';

void main() {
  test('is true when Groq accepts the key', () async {
    late http.Request sent;
    final service = GroqApiService(
      client: MockClient((request) async {
        sent = request;
        return chatReply('Hi');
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
}
