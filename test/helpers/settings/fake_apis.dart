import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response groqReply(Map<String, dynamic> message) {
  return http.Response(
    jsonEncode({
      'choices': [
        {'message': message},
      ],
    }),
    200,
  );
}

MockClient fakeApis({
  http.Response? groq,
  Object? braveImages,
  List<Uri>? requested,
}) {
  return MockClient((request) async {
    requested?.add(request.url);
    if (request.url.host == 'api.groq.com') {
      return groq ?? groqReply({'content': ''});
    }
    if (request.url.path == '/res/v1/images/search') {
      return http.Response(
        jsonEncode(braveImages ?? {'results': <dynamic>[]}),
        200,
      );
    }
    return http.Response('', 404);
  });
}
