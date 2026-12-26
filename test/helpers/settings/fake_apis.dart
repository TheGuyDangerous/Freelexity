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

MockClient fakeApis({http.Response? groq}) {
  return MockClient((request) async {
    if (request.url.host == 'api.groq.com') {
      return groq ?? groqReply({'content': ''});
    }
    return http.Response('', 404);
  });
}
