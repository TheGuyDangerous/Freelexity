import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:freelexity/services/llm/claude/claude_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const testClaudeKey = 'sk-ant-api03-test';

void saveClaudeKey([String key = testClaudeKey]) =>
    FlutterSecureStorage.setMockInitialValues({'claudeApiKey': key});

void forgetClaudeKey() => FlutterSecureStorage.setMockInitialValues({});

class FakeClaude {
  final List<http.Request> requests = [];
  int status = 200;
  List<Map<String, Object?>> events = claudeEvents(['Paris.']);
  Object body = const {'data': <Object>[]};
  Object? failure;

  late final http.Client client = MockClient.streaming((request, bytes) async {
    final body = await bytes.bytesToString();
    requests.add(
      http.Request(request.method, request.url)
        ..headers.addAll(request.headers)
        ..body = body,
    );
    if (failure != null) throw failure!;
    final reply = Stream.fromIterable(_reply(request.url.path));
    return http.StreamedResponse(reply.map(utf8.encode), status);
  });

  late final ClaudeApi api = ClaudeApi(client: client);

  Map<String, dynamic> get sent =>
      jsonDecode(requests.last.body) as Map<String, dynamic>;

  List<String> _reply(String path) {
    if (status != 200 || path.endsWith('/models')) return [jsonEncode(body)];
    return [
      for (final event in events)
        'event: ${event['type']}\ndata: ${jsonEncode(event)}\n\n',
    ];
  }
}

List<Map<String, Object?>> claudeEvents(
  List<String> texts, {
  String? stopReason = 'end_turn',
  String model = 'claude-opus-5-5',
}) => [
  {
    'type': 'message_start',
    'message': {'model': model, 'content': <Object>[]},
  },
  {'type': 'ping'},
  for (final text in texts)
    {
      'type': 'content_block_delta',
      'index': 0,
      'delta': {'type': 'text_delta', 'text': text},
    },
  if (stopReason != null)
    {
      'type': 'message_delta',
      'delta': {'stop_reason': stopReason},
    },
];

Map<String, Object> claudeError(String type, [String? code]) => {
  'type': 'error',
  'error': {
    'type': type,
    'message': 'What Anthropic says',
    'details': code == null ? null : {'error_code': code},
  },
};
