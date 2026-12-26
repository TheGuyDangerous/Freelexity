import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/disambiguation_agent_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/disambiguation_cases.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test(
    'returns nothing for a response that is not a chat completion',
    () async {
      expect(
        await optionsFor('jaguar', http.Response('{"choices": []}', 200)),
        isEmpty,
      );
    },
  );

  test('returns nothing when the request fails', () async {
    expect(
      await optionsFor('jaguar', http.Response('rate limited', 429)),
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
}
