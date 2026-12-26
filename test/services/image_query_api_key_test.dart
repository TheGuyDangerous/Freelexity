import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/image_query_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/image_query.dart';

import 'package:freelexity/services/image_query_errors.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test('throws MissingGroqApiKeyException without calling Groq', () async {
    SharedPreferences.setMockInitialValues({'groqApiKey': '  '});
    var calls = 0;
    final service = ImageQueryService(
      client: MockClient((_) async {
        calls++;
        return modelAnswer('unused');
      }),
    );

    expect(await service.hasApiKey(), isFalse);
    await expectLater(
      service.describe(photoBytes),
      throwsA(isA<MissingGroqApiKeyException>()),
    );
    expect(calls, 0);
  });

  test('reports a key with hasApiKey', () async {
    final service = ImageQueryService(
      client: MockClient((_) async {
        fail('hasApiKey must not call Groq');
      }),
    );
    expect(await service.hasApiKey(), isTrue);
  });

  test('reads the key through readApiKey when one is given', () async {
    late http.Request sent;
    final service = ImageQueryService(
      readApiKey: () async => 'other-key',
      client: MockClient((request) async {
        sent = request;
        return modelAnswer('a cat');
      }),
    );

    await service.describe(photoBytes);

    expect(sent.headers['Authorization'], 'Bearer other-key');
  });
}
