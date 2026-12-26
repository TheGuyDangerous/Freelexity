import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/image_picker_service.dart';
import 'package:freelexity/services/image_query_service.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'image_query.dart';

import 'package:freelexity/services/picked_image.dart';

final testPhoto = PickedImage(
  bytes: Uint8List.fromList([9, 8, 7]),
  mimeType: 'image/png',
);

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

ImageQueryService groqDescriber({
  String? apiKey = 'test-key',
  void Function(http.Request request)? onRequest,
}) => ImageQueryService(
  readApiKey: () async => apiKey,
  readLlmSettings: () async => const LlmSettings(),
  client: MockClient((request) async {
    onRequest?.call(request);
    return modelAnswer('Eiffel Tower history');
  }),
);
