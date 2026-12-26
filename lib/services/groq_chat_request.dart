import 'dart:convert';

import 'package:http/http.dart' as http;

const String groqModel = 'llama-3.3-70b-versatile';

const String _groqUrl = 'https://api.groq.com/openai/v1/chat/completions';

Future<http.Response> sendToGroq(
  Map<String, Object> request, {
  required String apiKey,
  required Duration timeout,
  http.Client? client,
}) {
  final post = client?.post ?? http.post;
  return post(
    Uri.parse(_groqUrl),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    },
    body: jsonEncode({'model': groqModel, ...request}),
  ).timeout(timeout);
}

Map<String, Object> groqChat({
  required String system,
  required String user,
  required int maxTokens,
  required double temperature,
}) => {
  'messages': [
    {'role': 'system', 'content': system},
    {'role': 'user', 'content': user},
  ],
  'max_tokens': maxTokens,
  'temperature': temperature,
};
