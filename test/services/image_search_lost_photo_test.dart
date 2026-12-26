import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/image_query_service.dart';
import 'package:freelexity/services/image_search_service.dart';

import '../helpers/image_search_fakes.dart';

void main() {
  test('searches for the photo Android kept for the app', () async {
    var requests = 0;
    final service = ImageSearchService(
      picker: FakePicker(null, lost: testPhoto),
      describer: groqDescriber(onRequest: (_) => requests++),
    );
    var picked = 0;

    final query = await service.queryFromLostImage(onPicked: () => picked++);

    expect(query, 'Eiffel Tower history');
    expect(picked, 1);
    expect(requests, 1);
  });

  test('does nothing without a kept photo', () async {
    var requests = 0;
    final service = ImageSearchService(
      picker: FakePicker(null),
      describer: groqDescriber(onRequest: (_) => requests++),
    );

    expect(await service.queryFromLostImage(), isNull);
    expect(requests, 0);
  });

  test('asks for a Groq key for a kept photo', () async {
    final service = ImageSearchService(
      picker: FakePicker(null, lost: testPhoto),
      describer: groqDescriber(apiKey: null),
    );

    await expectLater(
      service.queryFromLostImage(),
      throwsA(isA<MissingGroqApiKeyException>()),
    );
  });
}
