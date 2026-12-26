import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_input/whisper_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

late List<http.Request> requests;
final audio = utf8.encode('fake-m4a-bytes');

void setUpWhisperService() {
  setUp(() {
    requests = [];
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });
}

WhisperService serviceReplying(http.Response reply) {
  return WhisperService(
    client: MockClient((request) async {
      requests.add(request);
      return reply;
    }),
  );
}
