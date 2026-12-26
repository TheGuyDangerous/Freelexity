import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../l10n/l10n.dart';
import '../prompt/large_model_prompt.dart';
import '../summarization_provider.dart';
import 'groq_reply.dart';

class GroqApiService {
  static const String model = 'llama-3.3-70b-versatile';
  static const String modelName = 'Llama 3.3 70B';
  static const String _url = 'https://api.groq.com/openai/v1/chat/completions';

  final http.Client? _client;
  final Duration timeout;

  GroqApiService({this._client, this.timeout = const Duration(seconds: 60)});

  Future<String> summarizeContent(String content, String userQuery) {
    final prompt = largeModelPrompt(question: userQuery, content: content);
    return chat(
      system: prompt.system,
      user: prompt.user,
      maxTokens: 1500,
      temperature: 0.2,
    );
  }

  Future<String> chat({
    required String system,
    required String user,
    required int maxTokens,
    required double temperature,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('groqApiKey') ?? '';
    if (apiKey.isEmpty) throw SummarizationException(L10n.current.groqNoKey);

    final request = {
      'messages': [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ],
      'max_tokens': maxTokens,
      'temperature': temperature,
    };
    try {
      return readGroqReply(await _send(request, apiKey));
    } on TimeoutException {
      final seconds = L10n.current.durationSeconds(timeout.inSeconds);
      throw SummarizationException(L10n.current.groqTimeout(seconds));
    } on SocketException {
      throw SummarizationException(L10n.current.groqUnreachable);
    } on http.ClientException {
      throw SummarizationException(L10n.current.groqUnreachable);
    }
  }

  Future<bool> validateApiKey(String apiKey) async {
    try {
      final response = await _send({
        'messages': [
          {'role': 'user', 'content': 'Hello'},
        ],
        'max_tokens': 5,
      }, apiKey);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<http.Response> _send(Map<String, Object> request, String apiKey) {
    final post = _client?.post ?? http.post;
    return post(
      Uri.parse(_url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({'model': model, ...request}),
    ).timeout(timeout);
  }
}
