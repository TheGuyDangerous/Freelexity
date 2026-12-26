import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:freelexity/services/image_picker_service.dart';
import 'package:freelexity/services/image_query_service.dart';
import 'package:freelexity/services/image_search_service.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:freelexity/services/quick_actions/quick_action_source.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Quick actions the test sends by hand.
class FakeQuickActionSource implements QuickActionSource {
  final controller = StreamController<QuickAction>();

  void send(QuickAction action) => controller.add(action);

  @override
  Stream<QuickAction> launches() => controller.stream;
}

/// A picker that returns [image], or throws [error], and records the sources.
class FakeImagePicker implements ImagePickerService {
  FakeImagePicker({this.image, this.error});

  PickedImage? image;
  Object? error;
  final sources = <ImagePickSource>[];

  @override
  Future<PickedImage?> pick(ImagePickSource source) async {
    sources.add(source);
    if (error != null) throw error!;
    return image;
  }

  /// What Android kept from before the app was stopped.
  PickedImage? lost;
  int lostReads = 0;

  @override
  Future<PickedImage?> retrieveLost() async {
    lostReads++;
    final image = lost;
    lost = null;
    return image;
  }
}

final testPhoto = PickedImage(
  bytes: Uint8List.fromList([1, 2, 3]),
  mimeType: 'image/jpeg',
);

/// Groq on a [MockClient]: answers [query], or [status] without a body.
/// [hold] keeps the answer back until it completes.
ImageQueryService fakeGroq({
  String? apiKey = 'test-key',
  String query = 'Golden Gate Bridge history',
  int status = 200,
  Future<void>? hold,
  List<http.Request>? requests,
}) =>
    ImageQueryService(
      readApiKey: () async => apiKey,
      readLlmSettings: () async => const LlmSettings(),
      client: MockClient((request) async {
        requests?.add(request);
        if (hold != null) await hold;
        if (status != 200) return http.Response('{}', status);
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {'content': query},
              },
            ],
          }),
          200,
        );
      }),
    );

ImageSearchService fakeImageSearch({
  FakeImagePicker? picker,
  ImageQueryService? groq,
}) =>
    ImageSearchService(
      picker: picker ?? FakeImagePicker(image: testPhoto),
      describer: groq ?? fakeGroq(),
    );
