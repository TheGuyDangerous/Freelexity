import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/determiner_replies.dart';
import '../helpers/json_replies.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test('reports a reply that is not JSON as a parsing error', () async {
    final result = await detect(
      'jaguar',
      chatReply('Sure! The query is ambiguous.'),
    );

    expect(result.isAmbiguous, isFalse);
    expect(result.ambiguityType, 'parsing_error');
  });

  test(
    'reports a reply that is not a JSON object as a parsing error',
    () async {
      final result = await detect(
        'jaguar',
        chatReply('[true, 0.9, "homonym"]'),
      );

      expect(result.isAmbiguous, isFalse);
      expect(result.ambiguityType, 'parsing_error');
    },
  );

  test('reports fields of the wrong type as a parsing error', () async {
    for (final reply in [
      '{"isAmbiguous": "yes", "confidenceScore": 0.9}',
      '{"isAmbiguous": true, "confidenceScore": "high"}',
      '{"isAmbiguous": true, "confidenceScore": 0.9, "ambiguityType": 3}',
    ]) {
      final result = await detect('jaguar', chatReply(reply));

      expect(result.isAmbiguous, isFalse, reason: reply);
      expect(result.ambiguityType, 'parsing_error', reason: reply);
    }
  });

  test('reports a message without text as a parsing error', () async {
    final result = await detect('jaguar', chatReply(null));

    expect(result.ambiguityType, 'parsing_error');
  });
}
