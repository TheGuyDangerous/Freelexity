import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/query/image_query_service.dart';
import 'package:freelexity/services/photo/image_search_service.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/photo/fake_image_search.dart';
import '../../helpers/photo/fake_photo_picker.dart';
import '../../helpers/photo/image_query.dart';
import '../../helpers/search/json_replies.dart';

import 'package:freelexity/services/photo/picked_image.dart';
import 'package:freelexity/services/photo/query/image_query_errors.dart';

void main() {
  test('picks a photo from the source and asks Groq for a query', () async {
    final picker = FakePhotoPicker(image: testPhoto);
    final requests = <http.Request>[];
    final service = ImageSearchService(
      picker: picker,
      describer: fakeDescriber(requests: requests),
    );
    var picked = 0;

    final query = await service.queryFromImage(
      ImagePickSource.gallery,
      onPicked: () => picked++,
    );

    expect(query, 'Golden Gate Bridge history');
    expect(picker.sources, [ImagePickSource.gallery]);
    expect(picked, 1);
    final messages = sentMessages(sentJson(requests.single));
    final content = (messages[0]['content'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(content[1]['image_url'], {
      'url': 'data:image/png;base64,${base64Encode(testPhoto.bytes)}',
    });
  });

  test('returns null and skips Groq when the user cancels', () async {
    final requests = <http.Request>[];
    final service = ImageSearchService(
      picker: FakePhotoPicker(),
      describer: fakeDescriber(requests: requests),
    );
    var picked = 0;

    final query = await service.queryFromImage(
      ImagePickSource.camera,
      onPicked: () => picked++,
    );

    expect(query, isNull);
    expect(requests, isEmpty);
    expect(picked, 0);
  });

  test('opens the camera for a local server without a Groq key', () async {
    final picker = FakePhotoPicker(image: testPhoto);
    final service = ImageSearchService(
      picker: picker,
      describer: ImageQueryService(
        readApiKey: () async => null,
        readLlmSettings: () async => const LlmSettings(
          provider: SummarizationProviderType.localServer,
          serverEndpoint: 'http://192.168.1.10:11434',
          serverModel: 'llava:7b',
        ),
        client: MockClient((_) async => modelAnswer('Big Ben')),
      ),
    );

    expect(await service.queryFromImage(ImagePickSource.camera), 'Big Ben');
    expect(picker.sources, [ImagePickSource.camera]);
  });

  test('does not open the camera without a Groq key', () async {
    final picker = FakePhotoPicker(image: testPhoto);
    final service = ImageSearchService(
      picker: picker,
      describer: fakeDescriber(apiKey: null),
    );

    await expectLater(
      service.queryFromImage(ImagePickSource.camera),
      throwsA(isA<MissingGroqApiKeyException>()),
    );
    expect(picker.sources, isEmpty);
  });
}
