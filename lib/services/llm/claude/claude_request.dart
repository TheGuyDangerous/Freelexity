import 'dart:convert';

import 'package:http/http.dart' as http;

import 'claude_exception.dart';
import 'claude_key.dart';

const String _baseUrl = 'https://api.anthropic.com/v1';
const String _version = '2026-10-21';
const String _fallbackBeta = 'server-side-fallback-2026-07-01';
const int _maxTokens = 8000;

http.Request claudeMessageRequest({
  required String key,
  required String model,
  required Object content,
  String? system,
}) {
  final hasFallback = !model.startsWith('claude-haiku');
  return http.Request('POST', Uri.parse('$_baseUrl/messages'))
    ..headers.addAll({
      ..._headers(key),
      'content-type': 'application/json',
      if (hasFallback) 'anthropic-beta': _fallbackBeta,
    })
    ..body = jsonEncode({
      'model': model,
      'max_tokens': _maxTokens,
      'stream': true,
      'output_config': {'effort': 'low'},
      if (hasFallback) 'fallbacks': 'default',
      'system': ?system,
      'messages': [
        {'role': 'user', 'content': content},
      ],
    });
}

http.Request claudeModelsRequest(String key) =>
    http.Request('GET', Uri.parse('$_baseUrl/models?limit=100'))
      ..headers.addAll(_headers(key));

Map<String, String> _headers(String key) {
  if (!canUseClaudeKey(key)) throw ClaudeException(ClaudeProblem.wrongKey);
  return {
    if (isClaudeAccessToken(key))
      'Authorization': 'Bearer $key'
    else
      'x-api-key': key,
    'anthropic-version': _version,
  };
}
