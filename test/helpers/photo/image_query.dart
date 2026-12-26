import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/query/image_query_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:freelexity/services/photo/query/image_query_errors.dart';

final photoBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

http.Response modelAnswer(String content) => http.Response(
  jsonEncode({
    'choices': [
      {
        'message': {'role': 'assistant', 'content': content},
      },
    ],
  }),
  200,
  headers: {'content-type': 'application/json'},
);

ImageQueryService queryServiceAnswering(http.Response response) =>
    ImageQueryService(client: MockClient((_) async => response));

Future<void> expectQueryError(ImageQueryService service, Object? message) {
  return expectLater(
    service.describe(photoBytes),
    throwsA(
      isA<ImageQueryException>().having((e) => e.message, 'message', message),
    ),
  );
}
