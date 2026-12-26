import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response jsonReply(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response chatReply(String? content) => jsonReply({
  'choices': [
    {
      'message': {'role': 'assistant', 'content': content},
    },
  ],
});

http.Response chatReplyWithoutCharset(String content) => http.Response.bytes(
  utf8.encode(
    jsonEncode({
      'choices': [
        {
          'message': {'content': content},
        },
      ],
    }),
  ),
  200,
  headers: {'content-type': 'application/json'},
);

MockClient replyingClient(
  http.Response reply, [
  List<http.Request>? requests,
]) => MockClient((request) async {
  requests?.add(request);
  return reply;
});

Map<String, dynamic> sentJson(http.Request request) =>
    jsonDecode(request.body) as Map<String, dynamic>;

List<Map<String, dynamic>> sentMessages(Map<String, dynamic> body) =>
    (body['messages'] as List<dynamic>).cast<Map<String, dynamic>>();
