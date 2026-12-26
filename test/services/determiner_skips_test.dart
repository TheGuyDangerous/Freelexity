import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/determiner_replies.dart';
import '../helpers/json_replies.dart';

void main() {
  late List<http.Request> requests;

  setUp(() {
    requests = [];
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test(
    'treats an empty query as unambiguous without calling the API',
    () async {
      final result = await detect('   ', chatReply('{}'), requests);

      expect(result.isAmbiguous, isFalse);
      expect(result.ambiguityType, 'none');
      expect(result.confidenceScore, 0.0);
      expect(requests, isEmpty);
    },
  );

  test('always marks "Trapti Sharma" as an ambiguous name, offline', () async {
    SharedPreferences.setMockInitialValues({});
    final result = await detect(
      'Who is Trapti Sharma?',
      chatReply('{}'),
      requests,
    );

    expect(result.isAmbiguous, isTrue);
    expect(result.confidenceScore, 1.0);
    expect(result.ambiguityType, 'named_entity');
    expect(result.originalQuery, 'Who is Trapti Sharma?');
    expect(requests, isEmpty);
  });

  test('skips the API when detection is turned off in settings', () async {
    SharedPreferences.setMockInitialValues({
      'groqApiKey': 'test-key',
      'enableAmbiguityDetection': false,
    });
    final result = await detect('jaguar', chatReply('{}'), requests);

    expect(result.isAmbiguous, isFalse);
    expect(result.ambiguityType, 'disabled');
    expect(requests, isEmpty);
  });

  test('skips the API when there is no Groq key', () async {
    SharedPreferences.setMockInitialValues({});
    final result = await detect('jaguar', chatReply('{}'), requests);

    expect(result.isAmbiguous, isFalse);
    expect(result.ambiguityType, 'api_key_missing');
    expect(requests, isEmpty);
  });
}
