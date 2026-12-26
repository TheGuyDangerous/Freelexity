import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/query/image_query_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/photo/image_query.dart';

import 'package:freelexity/services/photo/query/image_query_errors.dart';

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

    expect(await service.canDescribe(), isFalse);
    await expectLater(
      service.describe(photoBytes),
      throwsA(isA<MissingGroqApiKeyException>()),
    );
    expect(calls, 0);
  });

  test('can describe a photo with a key', () async {
    final service = ImageQueryService(
      client: MockClient((_) async {
        fail('canDescribe must not call Groq');
      }),
    );
    expect(await service.canDescribe(), isTrue);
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
