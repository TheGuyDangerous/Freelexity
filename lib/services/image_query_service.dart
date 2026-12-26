import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';
import 'llm/chat_completion.dart';
import 'llm/llm_settings.dart';
import 'llm/local_server_provider.dart';

/// Thrown when a photo search needs Groq but no Groq API key is saved.
class MissingGroqApiKeyException implements Exception {
  const MissingGroqApiKeyException();

  @override
  String toString() => 'MissingGroqApiKeyException: no Groq API key is set';
}

/// A photo could not be turned into a search query. [message] is meant for
/// the user, in the app's language.
class ImageQueryException implements Exception {
  const ImageQueryException(this.message);

  final String message;

  @override
  String toString() => 'ImageQueryException: $message';
}

/// Turns a photo into a web search query with a Groq vision model, or,
/// without a Groq key, with the local server picked for summaries.
///
/// Uses the same `groqApiKey` preference as the rest of the app.
class ImageQueryService {
  ImageQueryService({
    this._client,
    Future<String?> Function()? readApiKey,
    Future<LlmSettings> Function()? readLlmSettings,
    this.model = defaultModel,
    this.timeout = defaultTimeout,
  }) : _readApiKey = readApiKey ?? _apiKeyFromPreferences,
       _readLlmSettings = readLlmSettings ?? LlmSettingsStore().load;

  static const String defaultModel = 'qwen/qwen3.8-27b';
  static final Uri endpoint = Uri.parse(
    'https://api.groq.com/openai/v1/chat/completions',
  );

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

  /// The summarization settings, for a local server to send photos to.
  final Future<LlmSettings> Function() _readLlmSettings;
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

  /// Whether [describe] has a model to send the photo to: Groq with a saved
  /// key, or the local server picked for summaries.
  Future<bool> canDescribe() async => await _target() != null;

  /// Groq when a key is saved, else the local OpenAI-compatible server
  /// picked for summaries (Ollama, LM Studio and llama.cpp take images in
  /// the same request when the model understands them), else null.
  Future<_VisionTarget?> _target() async {
    final apiKey = await _apiKey();
    if (apiKey != null) {
      return _VisionTarget(
        url: endpoint,
        model: model,
        apiKey: apiKey,
        isLocal: false,
      );
    }
    final settings = await _readLlmSettings();
    if (settings.provider != SummarizationProviderType.localServer) {
      return null;
    }
    final base = LocalServerProvider.tryNormalizeEndpoint(
      settings.serverEndpoint,
    );
    final serverModel = settings.serverModel.trim();
    if (base == null || serverModel.isEmpty) return null;
    return _VisionTarget(
      url: base.replace(path: '${base.path}/v1/chat/completions'),
      model: serverModel,
      apiKey: settings.serverApiKey.trim(),
      isLocal: true,
    );
  }

  /// A search query for the image in [bytes].
  ///
  /// Throws [MissingGroqApiKeyException] without a Groq key or a local
  /// server, and [ImageQueryException] when the model fails or returns
  /// nothing usable.
  Future<String> describe(
    Uint8List bytes, {
    String mimeType = 'image/jpeg',
  }) async {
    final target = await _target();
    if (target == null) throw const MissingGroqApiKeyException();

    final body = jsonEncode({
      'model': target.model,
      'messages': [
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': _prompt},
            {
              'type': 'image_url',
              'image_url': {
                'url': 'data:$mimeType;base64,${base64Encode(bytes)}',
              },
            },
          ],
        },
      ],
      'temperature': 0.2,
      if (target.isLocal) ...{
        'max_tokens': 60,
        'stream': false,
      } else ...{
        'max_completion_tokens': 60,
        'reasoning_effort': 'none',
      },
    });
    final headers = {
      'Content-Type': 'application/json',
      if (target.apiKey.isNotEmpty) 'Authorization': 'Bearer ${target.apiKey}',
    };

    final client = _client ?? http.Client();
    final http.Response response;
    try {
      response = await client
          .post(target.url, headers: headers, body: body)
          // A vision model on a home computer reads a photo more slowly.
          .timeout(target.isLocal ? timeout * 3 : timeout);
    } on TimeoutException {
      throw ImageQueryException(L10n.current.photoSearchTimeout);
    } on Exception {
      throw ImageQueryException(
        target.isLocal
            ? L10n.current.localServerUnreachable(target.url.origin)
            : L10n.current.photoSearchUnreachable,
      );
    } finally {
      if (_client == null) client.close();
    }

    if (target.isLocal) {
      switch (response.statusCode) {
        case 200:
          break;
        case 401 || 403:
          throw ImageQueryException(
            L10n.current.localServerRefused(
              target.url.origin,
              '${response.statusCode}',
            ),
          );
        default:
          // Most often a model that does not take images.
          throw ImageQueryException(
            L10n.current.photoSearchLocalFailed(target.model),
          );
      }
    } else {
      switch (response.statusCode) {
        case 200:
          break;
        case 401:
          throw ImageQueryException(L10n.current.photoSearchKeyRejected);
        case 413:
          throw ImageQueryException(L10n.current.photoSearchTooLarge);
        case 429:
          throw ImageQueryException(L10n.current.photoSearchRateLimited);
        default:
          throw ImageQueryException(
            L10n.current.photoSearchUnreadable('${response.statusCode}'),
          );
      }
    }

    final query = cleanQuery(_content(response.body));
    if (query.isEmpty) {
      throw ImageQueryException(L10n.current.photoSearchNothingFound);
    }
    return query;
  }

  static String _content(String responseBody) {
    try {
      final content = chatCompletionContent(jsonDecode(responseBody));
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
          RegExp(r'^(search\s+)?query\s*:\s*', caseSensitive: false),
          '',
        )
        .replaceAll(RegExp(r'''^["'`*\s]+|["'`*\s]+$'''), '')
        .replaceFirst(RegExp(r'\.$'), '')
        .trim();
    if (text.length <= maxQueryLength) return text;
    final cut = text.substring(0, maxQueryLength);
    final lastSpace = cut.lastIndexOf(' ');
    return (lastSpace > 0 ? cut.substring(0, lastSpace) : cut).trim();
  }
}

/// Where [ImageQueryService.describe] sends a photo.
class _VisionTarget {
  const _VisionTarget({
    required this.url,
    required this.model,
    required this.apiKey,
    required this.isLocal,
  });

  final Uri url;
  final String model;

  /// Empty for a local server without a key.
  final String apiKey;
  final bool isLocal;
}
