import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/disambiguation_agent_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/disambiguation_cases.dart';
import '../helpers/json_replies.dart';

const query = 'trapti sharma';

void main() {
  late List<http.Request> requests;

  setUp(() {
    requests = [];
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test('offers the two fixed profiles without a Groq key', () async {
    SharedPreferences.setMockInitialValues({});
    final options = await optionsFor(query, chatReply('[]'), requests);

    expect(options.map((o) => o.displayText), [
      'Dr. Trapti Sharma - VIT Bhopal (PHD)',
      'Trapti Sharma - Senior System Engineer',
    ]);
    expect(
      options.first.enhancedQuery,
      'Dr. Trapti Sharma VIT Bhopal professor PhD',
    );
    expect(requests, isEmpty);
  });

  test('keeps the fixed profiles when the API call fails', () async {
    final options = await optionsFor(
      query,
      http.Response('oops', 500),
      requests,
    );

    expect(options, hasLength(2));
    expect(requests, hasLength(1));
  });

  test('keeps the fixed profiles when the reply is not JSON', () async {
    expect(await optionsFor(query, chatReply('not json')), hasLength(2));
  });

  test('keeps the fixed profiles when an extra profile is malformed', () async {
    final options = await optionsFor(
      query,
      optionsReply([
        {'displayText': 'Trapti Sharma - Cardiologist'},
        {'displayText': 42},
      ]),
    );

    expect(options.map((o) => o.displayText), [
      'Dr. Trapti Sharma - VIT Bhopal (PHD)',
      'Trapti Sharma - Senior System Engineer',
    ]);
  });

  test('keeps the fixed profiles on a network error', () async {
    final service = DisambiguationAgentService(
      client: MockClient((_) async => throw const SocketException('offline')),
    );

    expect(
      await service.generateOptions(ambiguous(query), searchResults),
      hasLength(2),
    );
  });
}
