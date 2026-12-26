import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/determiner_agent_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/determiner_replies.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test('reports a failed request as an API error', () async {
    final result = await detect(
      'jaguar',
      http.Response('{"error": "bad key"}', 401),
    );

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
    final result = await detect(
      'jaguar',
      http.Response('{"unexpected": true}', 200),
    );

    expect(result.ambiguityType, 'service_error');
  });
}
