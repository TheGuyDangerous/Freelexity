import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/speaking/eleven_labs_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final mp3 = Uint8List.fromList([0x49, 0x44, 0x33, 4, 0]);
final requests = <http.Request>[];

ElevenLabsApi api(Future<http.Response> Function(http.Request) answer) =>
    ElevenLabsApi(
      apiKey: ' sk_test ',
      client: MockClient((request) {
        requests.add(request);
        return answer(request);
      }),
    );
