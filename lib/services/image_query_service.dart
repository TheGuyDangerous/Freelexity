import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Thrown when a photo search needs Groq but no Groq API key is saved.
class MissingGroqApiKeyException implements Exception {
  const MissingGroqApiKeyException();

  @override
  String toString() => 'MissingGroqApiKeyException: no Groq API key is set';
}

/// A photo could not be turned into a search query. [message] is meant for
/// the user.
class ImageQueryException implements Exception {
  const ImageQueryException(this.message);

  final String message;

  @override
  String toString() => 'ImageQueryException: $message';
}

/// Turns a photo into a web search query with a Groq vision model.
///
/// Uses the same `groqApiKey` preference as the rest of the app.
class ImageQueryService {
  ImageQueryService({
    http.Client? client,
    Future<String?> Function()? readApiKey,
    this.model = defaultModel,
    this.timeout = defaultTimeout,
  })  : _client = client,
        _readApiKey = readApiKey ?? _apiKeyFromPreferences;

  static const String defaultModel = 'qwen/qwen3.8-27b';
  static final Uri endpoint =
      Uri.parse('https://api.groq.com/openai/v1/chat/completions');

  /// How long [describe] waits for Groq's answer before giving up.
  static const Duration defaultTimeout = Duration(seconds: 30);

  /// The longest query this returns; longer answers are cut at a word.
  static const int maxQueryLength = 120;

  static const String _prompt =
      'You turn photos into web search queries. Look at the image and write '
      'the one short search query (at most 12 words) that would best help '
      'someone learn about what it shows. Name specific things you can '
      'identify, such as landmarks, products, species or text. Reply with '
      'the query only: no quotes, no explanation.';

  final http.Client? _client;
  final Future<String?> Function() _readApiKey;
  final String model;
  final Duration timeout;

  static Future<String?> _apiKeyFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('groqApiKey');
  }

  Future<String?> _apiKey() async {
    final key = (await _readApiKey())?.trim();
    return key == null || key.isEmpty ? null : key;
  }

  /// Whether a Groq API key is saved, so [describe] can run.
  Future<bool> hasApiKey() async => await _apiKey() != null;

  /// A search query for the image in [bytes].
  ///
  /// Throws [MissingGroqApiKeyException] without a Groq key and
  /// [ImageQueryException] when Groq fails or returns nothing usable.
  Future<String> describe(Uint8List bytes,
      {String mimeType = 'image/jpeg'}) async {
    final apiKey = await _apiKey();
    if (apiKey == null) throw const MissingGroqApiKeyException();

    final body = jsonEncode({
      'model': model,
      'messages': [
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': _prompt},
            {
              'type': 'image_url',
              'image_url': {
                'url': 'data:$mimeType;base64,${base64Encode(bytes)}'
              },
            },
          ],
        },
      ],
      'temperature': 0.2,
      'max_completion_tokens': 60,
      'reasoning_effort': 'none',
    });
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };

    final client = _client ?? http.Client();
    final http.Response response;
    try {
      response = await client
          .post(endpoint, headers: headers, body: body)
          .timeout(timeout);
    } on TimeoutException {
      throw const ImageQueryException(
          'Groq took too long to answer. Try again in a moment.');
    } on Exception {
      throw const ImageQueryException(
          'Could not reach Groq. Check your connection and try again.');
    } finally {
      if (_client == null) client.close();
    }

    switch (response.statusCode) {
      case 200:
        break;
      case 401:
        throw const ImageQueryException(
            'Groq rejected your API key. Check it in Settings.');
      case 413:
        throw const ImageQueryException(
            'That image is too large. Try a smaller one.');
      case 429:
        throw const ImageQueryException(
            'Groq is rate limiting requests. Try again in a moment.');
      default:
        throw ImageQueryException(
            'Groq could not read the image (error ${response.statusCode}).');
    }

    final query = cleanQuery(_content(response.body));
    if (query.isEmpty) {
      throw const ImageQueryException(
          'Could not find anything to search for in that image.');
    }
    return query;
  }

  static String _content(String responseBody) {
    try {
      final data = jsonDecode(responseBody);
      final content = data['choices'][0]['message']['content'];
      return content is String ? content : '';
    } on Object {
      return '';
    }
  }

  /// The model's answer as a one-line query: without reasoning, labels,
  /// quotes or a trailing full stop, and at most [maxQueryLength] long.
  static String cleanQuery(String answer) {
    var text = answer.replaceAll(RegExp(r'<think>[\s\S]*?</think>'), '');
    final line = text
        .split('\n')
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => '');
    text = line
        .replaceFirst(
            RegExp(r'^(search\s+)?query\s*:\s*', caseSensitive: false), '')
        .replaceAll(RegExp(r'''^["'`*\s]+|["'`*\s]+$'''), '')
        .replaceFirst(RegExp(r'\.$'), '')
        .trim();
    if (text.length <= maxQueryLength) return text;
    final cut = text.substring(0, maxQueryLength);
    final lastSpace = cut.lastIndexOf(' ');
    return (lastSpace > 0 ? cut.substring(0, lastSpace) : cut).trim();
  }
}
