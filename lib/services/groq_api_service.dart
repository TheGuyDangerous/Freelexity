import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';

import 'llm/summarization_provider.dart';

class GroqApiService {
  GroqApiService({this._client, this.timeout = const Duration(seconds: 60)});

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

  Future<String> summarizeContent(String content, String userQuery) => chat(
    system: SummarizationPrompt.system,
    user: SummarizationPrompt.user(query: userQuery, content: content),
    maxTokens: 1000,
    temperature: 0.2,
  );

  /// One chat turn with the saved Groq key: the reply to [user] under the
  /// instructions in [system].
  ///
  /// Throws a [SummarizationException] with a message for the user.
  Future<String> chat({
    required String system,
    required String user,
    required int maxTokens,
    required double temperature,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final groqApiKey = prefs.getString('groqApiKey') ?? '';

    if (groqApiKey.isEmpty) {
      throw SummarizationException(L10n.current.groqNoKey);
    }

    final http.Response response;
    try {
      response = await _post(groqApiKey, {
        'model': model,
        'messages': [
          {'role': 'system', 'content': system},
          {'role': 'user', 'content': user},
        ],
        'max_tokens': maxTokens,
        'temperature': temperature,
      });
    } on TimeoutException {
      throw SummarizationException(
        L10n.current.groqTimeout(
          L10n.current.durationSeconds(timeout.inSeconds),
        ),
      );
    } on SocketException {
      throw SummarizationException(L10n.current.groqUnreachable);
    } on http.ClientException {
      throw SummarizationException(L10n.current.groqUnreachable);
    }

    switch (response.statusCode) {
      case 200:
        return _readSummary(response.body);
      case 401:
        throw SummarizationException(L10n.current.groqInvalidKey);
      case 429:
        throw SummarizationException(L10n.current.groqRateLimited);
      default:
        throw SummarizationException(
          L10n.current.groqFailed(
            '${response.statusCode}',
            _shorten(response.body),
          ),
        );
    }
  }

  String _readSummary(String body) {
    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>;
      final message =
          (choices.first as Map<String, dynamic>)['message']
              as Map<String, dynamic>;
      final summary = message['content'] as String?;
      if (summary == null || summary.trim().isEmpty) {
        throw SummarizationException(L10n.current.groqEmptySummary);
      }
      return summary;
    } on SummarizationException {
      rethrow;
    } catch (_) {
      throw SummarizationException(L10n.current.groqUnreadable);
    }
  }

  static String _shorten(String text) =>
      text.length <= 200 ? text : '${text.substring(0, 200)}...';

  Future<bool> validateApiKey(String apiKey) async {
    try {
      final response = await _post(apiKey, {
        'model': model,
        'messages': [
          {'role': 'user', 'content': 'Hello'},
        ],
        'max_tokens': 5,
      });

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
