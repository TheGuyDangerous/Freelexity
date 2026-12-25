import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'llm/summarization_provider.dart';

class GroqApiService {
  GroqApiService({
    http.Client? client,
    this.timeout = const Duration(seconds: 60),
  }) : _client = client;

  static const String model = 'llama-3.3-70b-versatile';
  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  /// Null uses a fresh client per request, as the app always has.
  final http.Client? _client;

  /// How long a request may take before it fails.
  final Duration timeout;

  Future<http.Response> _post(String apiKey, Map<String, Object> body) {
    final uri = Uri.parse(_baseUrl);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };
    final encoded = jsonEncode(body);
    final client = _client;
    final request = client != null
        ? client.post(uri, headers: headers, body: encoded)
        : http.post(uri, headers: headers, body: encoded);
    return request.timeout(timeout);
  }

  Future<String> summarizeContent(String content, String userQuery) async {
    final prefs = await SharedPreferences.getInstance();
    final groqApiKey = prefs.getString('groqApiKey') ?? '';

    if (groqApiKey.isEmpty) {
      throw const SummarizationException(
          'Groq API key is not set. Please add it in the settings.');
    }

    final http.Response response;
    try {
      response = await _post(groqApiKey, {
        'model': model,
        'messages': [
          {'role': 'system', 'content': SummarizationPrompt.system},
          {
            'role': 'user',
            'content':
                SummarizationPrompt.user(query: userQuery, content: content),
          },
        ],
        'max_tokens': 1000,
        'temperature': 0.2,
      });
    } on TimeoutException {
      throw SummarizationException(
          'Groq did not answer within ${timeout.inSeconds} seconds. Please try again.');
    } on SocketException {
      throw const SummarizationException(
          'Could not reach Groq. Please check your internet connection.');
    } on http.ClientException {
      throw const SummarizationException(
          'Could not reach Groq. Please check your internet connection.');
    }

    switch (response.statusCode) {
      case 200:
        return _readSummary(response.body);
      case 401:
        throw const SummarizationException(
            'Invalid API key. Please check your Groq API key in the settings.');
      case 429:
        throw const SummarizationException(
            'Rate limit exceeded. Please try again later.');
      default:
        throw SummarizationException(
            'Failed to summarize content: ${response.statusCode} - ${_shorten(response.body)}');
    }
  }

  String _readSummary(String body) {
    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>;
      final message = (choices.first as Map<String, dynamic>)['message']
          as Map<String, dynamic>;
      final summary = message['content'] as String?;
      if (summary == null || summary.trim().isEmpty) {
        throw const SummarizationException('Groq returned an empty summary.');
      }
      return summary;
    } on SummarizationException {
      rethrow;
    } catch (_) {
      throw const SummarizationException(
          'Groq sent a response the app could not read.');
    }
  }

  static String _shorten(String text) =>
      text.length <= 200 ? text : '${text.substring(0, 200)}...';

  Future<bool> validateApiKey(String apiKey) async {
    try {
      final response = await _post(apiKey, {
        'model': model,
        'messages': [
          {'role': 'user', 'content': 'Hello'}
        ],
        'max_tokens': 5,
      });

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
