import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/image_search_service.dart';
import 'package:freelexity/services/photo/query/image_query_errors.dart';
import 'package:http/http.dart' as http;

import '../../helpers/photo/fake_image_search.dart';
import '../../helpers/photo/fake_photo_picker.dart';

void main() {
  test('searches for the photo Android kept for the app', () async {
    final requests = <http.Request>[];
    final service = ImageSearchService(
      picker: FakePhotoPicker(lost: testPhoto),
      describer: fakeDescriber(requests: requests),
    );
    var picked = 0;

    final query = await service.queryFromLostImage(onPicked: () => picked++);

    expect(query, 'Golden Gate Bridge history');
    expect(picked, 1);
    expect(requests, hasLength(1));
  });

  test('does nothing without a kept photo', () async {
    final requests = <http.Request>[];
    final service = ImageSearchService(
      picker: FakePhotoPicker(),
      describer: fakeDescriber(requests: requests),
    );

    expect(await service.queryFromLostImage(), isNull);
    expect(requests, isEmpty);
  });

  test('needs a model that sees photos for a kept photo', () async {
    final service = ImageSearchService(
      picker: FakePhotoPicker(lost: testPhoto),
      describer: fakeDescriber(hasModel: false),
    );

    await expectLater(
      service.queryFromLostImage(),
      throwsA(isA<NoPhotoModelException>()),
    );
  });
}
