import 'dart:async';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';
import 'groq_chat_request.dart';
import 'groq_reply.dart';
import 'llm/summarization_provider.dart';

class GroqApiService {
  static const String model = groqModel;

  final http.Client? _client;
  final Duration timeout;

  GroqApiService({this._client, this.timeout = const Duration(seconds: 60)});

  Future<String> summarizeContent(String content, String userQuery) => chat(
    system: SummarizationPrompt.system,
    user: SummarizationPrompt.user(query: userQuery, content: content),
    maxTokens: 1000,
    temperature: 0.2,
  );

  Future<String> chat({
    required String system,
    required String user,
    required int maxTokens,
    required double temperature,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('groqApiKey') ?? '';
    if (apiKey.isEmpty) throw SummarizationException(L10n.current.groqNoKey);

    final request = groqChat(
      system: system,
      user: user,
      maxTokens: maxTokens,
      temperature: temperature,
    );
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

  Future<http.Response> _send(Map<String, Object> request, String apiKey) =>
      sendToGroq(request, apiKey: apiKey, timeout: timeout, client: _client);
}
