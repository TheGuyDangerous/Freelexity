import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/query/image_query_errors.dart';
import 'package:freelexity/services/photo/query/image_query_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/photo/image_query.dart';

void main() {
  test('asks the local server picked for summaries', () async {
    SharedPreferences.setMockInitialValues(chosenModel);
    late http.Request sent;
    final service = ImageQueryService(
      client: MockClient((request) async {
        sent = request;
        return modelAnswer('"Eiffel Tower at night"');
      }),
    );

    expect(await service.canDescribe(), isTrue);
    expect(await service.describe(photoBytes), 'Eiffel Tower at night');

    expect(
      sent.url.toString(),
      'http://192.168.1.10:11434/v1/chat/completions',
    );
    expect(sent.headers.containsKey('Authorization'), isFalse);
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body['model'], 'llava:7b');
    expect(body['max_tokens'], 60);
    final content =
        ((body['messages'] as List<dynamic>).first
                as Map<String, dynamic>)['content']
            as List<dynamic>;
    expect((content[1] as Map<String, dynamic>)['type'], 'image_url');
  });

  test('sends the server key when there is one', () async {
    SharedPreferences.setMockInitialValues({
      ...chosenModel,
      'localServerApiKey': 'lm-studio',
    });
    late http.Request sent;
    final service = ImageQueryService(
      client: MockClient((request) async {
        sent = request;
        return modelAnswer('query');
      }),
    );

    await service.describe(photoBytes);

    expect(sent.headers['Authorization'], 'Bearer lm-studio');
  });

  test('has nothing to ask with a model on this phone', () async {
    SharedPreferences.setMockInitialValues({
      ...chosenModel,
      'summarizationProvider': 'onDevice',
    });
    final service = ImageQueryService(
      client: MockClient((_) async => fail('nothing to call')),
    );

    expect(await service.canDescribe(), isFalse);
    await expectLater(
      service.describe(photoBytes),
      throwsA(isA<NoPhotoModelException>()),
    );
  });
}
