import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/disambiguation_cases.dart';
import '../helpers/json_replies.dart';
import '../helpers/l10n.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test('decodes the reply as UTF-8 when the server names no charset', () async {
    final options = await optionsFor(
      'weather in zurich',
      chatReplyWithoutCharset(
        jsonEncode([
          {
            'displayText': 'Zürich weather',
            'enhancedQuery': 'weather in Zürich – Switzerland',
          },
        ]),
      ),
    );

    expect(options.single.displayText, 'Zürich weather');
    expect(options.single.enhancedQuery, 'weather in Zürich – Switzerland');
  });

  test('names an option without a name in the app language', () async {
    useLocale('fr');
    final options = await optionsFor('jaguar', chatReply('[{}]'));

    expect(options.single.displayText, 'Option inconnue');
  });
}
