import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/image_picker_service.dart';
import 'package:freelexity/services/image_query_service.dart';
import 'package:freelexity/services/image_search_service.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class FakePicker implements ImagePickerService {
  FakePicker(this.image, {this.lost});

  final PickedImage? image;
  final PickedImage? lost;
  final sources = <ImagePickSource>[];

  @override
  Future<PickedImage?> pick(ImagePickSource source) async {
    sources.add(source);
    return image;
  }

  @override
  Future<PickedImage?> retrieveLost() async => lost;
}

ImageQueryService _describer({
  String? apiKey = 'test-key',
  void Function(http.Request request)? onRequest,
}) => ImageQueryService(
  readApiKey: () async => apiKey,
  readLlmSettings: () async => const LlmSettings(),
  client: MockClient((request) async {
    onRequest?.call(request);
    return http.Response(
      jsonEncode({
        'choices': [
          {
            'message': {'content': 'Eiffel Tower history'},
          },
        ],
      }),
      200,
    );
  }),
);

void main() {
  final photo = PickedImage(
    bytes: Uint8List.fromList([9, 8, 7]),
    mimeType: 'image/png',
  );

  group('ImageSearchService.queryFromImage', () {
    test('picks a photo from the source and asks Groq for a query', () async {
      final picker = FakePicker(photo);
      late Map<String, dynamic> body;
      final service = ImageSearchService(
        picker: picker,
        describer: _describer(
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
        'url': 'data:image/png;base64,${base64Encode(photo.bytes)}',
      });
    });

    test('returns null and skips Groq when the user cancels', () async {
      var requests = 0;
      final service = ImageSearchService(
        picker: FakePicker(null),
        describer: _describer(onRequest: (_) => requests++),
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
      final picker = FakePicker(photo);
      final service = ImageSearchService(
        picker: picker,
        describer: ImageQueryService(
          readApiKey: () async => null,
          readLlmSettings: () async => const LlmSettings(
            provider: SummarizationProviderType.localServer,
            serverEndpoint: 'http://192.168.1.10:11434',
            serverModel: 'llava:7b',
          ),
          client: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'choices': [
                  {
                    'message': {'content': 'Big Ben'},
                  },
                ],
              }),
              200,
            ),
          ),
        ),
      );

      expect(await service.queryFromImage(ImagePickSource.camera), 'Big Ben');
      expect(picker.sources, [ImagePickSource.camera]);
    });

    test('does not open the camera without a Groq key', () async {
      final picker = FakePicker(photo);
      final service = ImageSearchService(
        picker: picker,
        describer: _describer(apiKey: null),
      );

      await expectLater(
        service.queryFromImage(ImagePickSource.camera),
        throwsA(isA<MissingGroqApiKeyException>()),
      );
      expect(picker.sources, isEmpty);
    });
  });

  group('ImageSearchService.queryFromLostImage', () {
    test('searches for the photo Android kept for the app', () async {
      var requests = 0;
      final service = ImageSearchService(
        picker: FakePicker(null, lost: photo),
        describer: _describer(onRequest: (_) => requests++),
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
        describer: _describer(onRequest: (_) => requests++),
      );

      expect(await service.queryFromLostImage(), isNull);
      expect(requests, 0);
    });

    test('asks for a Groq key for a kept photo', () async {
      final service = ImageSearchService(
        picker: FakePicker(null, lost: photo),
        describer: _describer(apiKey: null),
      );

      await expectLater(
        service.queryFromLostImage(),
        throwsA(isA<MissingGroqApiKeyException>()),
      );
    });
  });
}
