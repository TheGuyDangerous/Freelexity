import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/image_query_service.dart';
import 'package:freelexity/services/image_search_service.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:http/testing.dart';

import '../helpers/image_search_fakes.dart';
import '../helpers/image_query.dart';

import 'package:freelexity/services/picked_image.dart';
import 'package:freelexity/services/image_query_errors.dart';

void main() {
  test('picks a photo from the source and asks Groq for a query', () async {
    final picker = FakePicker(testPhoto);
    late Map<String, dynamic> body;
    final service = ImageSearchService(
      picker: picker,
      describer: groqDescriber(
        onRequest: (request) {
          body = jsonDecode(request.body) as Map<String, dynamic>;
        },
      ),
    );
    var picked = 0;

    final query = await service.queryFromImage(
      ImagePickSource.gallery,
      onPicked: () => picked++,
    );

    expect(query, 'Eiffel Tower history');
    expect(picker.sources, [ImagePickSource.gallery]);
    expect(picked, 1);
    final messages = (body['messages'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final content = (messages[0]['content'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(content[1]['image_url'], {
      'url': 'data:image/png;base64,${base64Encode(testPhoto.bytes)}',
    });
  });

  test('returns null and skips Groq when the user cancels', () async {
    var requests = 0;
    final service = ImageSearchService(
      picker: FakePicker(null),
      describer: groqDescriber(onRequest: (_) => requests++),
    );
    var picked = 0;

    final query = await service.queryFromImage(
      ImagePickSource.camera,
      onPicked: () => picked++,
    );

    expect(query, isNull);
    expect(requests, 0);
    expect(picked, 0);
  });

  test('opens the camera for a local server without a Groq key', () async {
    final picker = FakePicker(testPhoto);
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
    final picker = FakePicker(testPhoto);
    final service = ImageSearchService(
      picker: picker,
      describer: groqDescriber(apiKey: null),
    );

    await expectLater(
      service.queryFromImage(ImagePickSource.camera),
      throwsA(isA<MissingGroqApiKeyException>()),
    );
    expect(picker.sources, isEmpty);
  });
}
