import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/disambiguation_cases.dart';
import '../helpers/json_replies.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test('returns nothing when the reply is not a JSON list', () async {
    expect(
      await optionsFor('jaguar', chatReply('{"displayText": "Jaguar"}')),
      isEmpty,
    );
  });

  test('returns nothing when the reply is not JSON at all', () async {
    expect(
      await optionsFor('jaguar', chatReply('Here are some options: ...')),
      isEmpty,
    );
  });

  test('returns nothing when an option is not a JSON object', () async {
    expect(
      await optionsFor(
        'jaguar',
        chatReply('[{"displayText": "Jaguar (animal)"}, "Jaguar Cars"]'),
      ),
      isEmpty,
    );
  });

  test('returns nothing when a field of an option is not a string', () async {
    for (final field in [
      'displayText',
      'description',
      'context',
      'enhancedQuery',
    ]) {
      expect(
        await optionsFor(
          'jaguar',
          optionsReply([
            {'displayText': 'Jaguar (animal)', field: 7},
          ]),
        ),
        isEmpty,
        reason: field,
      );
    }
  });

  test('returns nothing when the message has no text', () async {
    expect(
      await optionsFor(
        'jaguar',
        jsonReply({
          'choices': [
            {
              'message': {'role': 'assistant'},
            },
          ],
        }),
      ),
      isEmpty,
    );
  });
}
