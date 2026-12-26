import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/determiner_replies.dart';
import '../helpers/json_replies.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test(
    'reports an ambiguous query that reaches the default threshold',
    () async {
      final result = await detect(
        'jaguar',
        chatReply(
          '{"isAmbiguous": true, "confidenceScore": 0.45, "ambiguityType": "homonym"}',
        ),
      );

      expect(result.isAmbiguous, isTrue);
      expect(result.confidenceScore, 0.45);
      expect(result.ambiguityType, 'homonym');
      expect(result.originalQuery, 'jaguar');
    },
  );

  test('ignores ambiguity below the default threshold of 0.45', () async {
    final result = await detect(
      'jaguar',
      chatReply(
        '{"isAmbiguous": true, "confidenceScore": 0.44, "ambiguityType": "homonym"}',
      ),
    );

    expect(result.isAmbiguous, isFalse);
    expect(result.confidenceScore, 0.44);
    expect(result.ambiguityType, 'homonym');
  });

  test('uses the threshold saved in settings', () async {
    SharedPreferences.setMockInitialValues({
      'groqApiKey': 'test-key',
      'ambiguityThreshold': 0.9,
    });
    final result = await detect(
      'MIT ranking',
      chatReply(
        '{"isAmbiguous": true, "confidenceScore": 0.8, "ambiguityType": "acronym"}',
      ),
    );

    expect(result.isAmbiguous, isFalse);
    expect(result.confidenceScore, 0.8);
  });

  test('accepts a whole-number confidence score', () async {
    final result = await detect(
      'MIT ranking',
      chatReply(
        '{"isAmbiguous": true, "confidenceScore": 1, "ambiguityType": "acronym"}',
      ),
    );

    expect(result.isAmbiguous, isTrue);
    expect(result.confidenceScore, 1.0);
  });
}
