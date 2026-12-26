import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException, TlsException;

import 'package:http/http.dart' as http;

import '../../l10n/l10n.dart';

import 'summarization_provider.dart';

/// What a connection test found, written for the settings screen in the
/// app's language.
class ConnectionTestResult {
  const ConnectionTestResult({
    required this.success,
    required this.message,
    this.models = const [],
  });

  final bool success;
  final String message;

  /// The models the server offers, empty when the test failed.
  final List<String> models;
}

/// Summarizes with a model served on the user's network by an
/// OpenAI-compatible server: Ollama, LM Studio, llama.cpp's `llama-server`
/// and others that expose `/v1/chat/completions`.
class LocalServerProvider implements SummarizationProvider {
  LocalServerProvider({
    required this.endpoint,
    required this.model,
    this.apiKey = '',
    this._client,
    this.connectTimeout = const Duration(seconds: 8),
    this.requestTimeout = const Duration(minutes: 3),
    this.maxTokens = 1000,
  });

  /// The server address as the user typed it, for example
  /// `http://192.168.1.10:11434` or `http://192.168.1.10:1234/v1`.
  final String endpoint;
  final String model;

  /// Sent as a bearer token when not empty; most local servers need none.
  final String apiKey;

  /// Limit for the quick calls: listing models and testing the connection.
  final Duration connectTimeout;

  /// Limit for a summary. Local models on modest hardware can be slow.
  final Duration requestTimeout;
  final int maxTokens;

  final http.Client? _client;

  @override
  String get id {
    final base = tryNormalizeEndpoint(endpoint);
    return 'server:${base ?? endpoint}:$model';
  }

  @override
  String get displayName => 'Local server';

  /// Returns the server's base address (scheme, host, port and any proxy
  /// path) with API suffixes such as `/v1` removed, or null when [endpoint]
  /// is not a usable http(s) address.
  static Uri? tryNormalizeEndpoint(String endpoint) {
    var text = endpoint.trim();
    if (text.isEmpty) return null;
    if (!text.contains('://')) text = 'http://$text';

    final uri = Uri.tryParse(text);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return null;
    }

    var path = uri.path.replaceAll(RegExp(r'/+$'), '');
    for (final suffix in const [
      '/chat/completions',
      '/models',
      '/v1',
      '/api/tags',
      '/api',
    ]) {
      if (path.endsWith(suffix)) {
        path = path.substring(0, path.length - suffix.length);
      }
    }
    return Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: path,
    );
  }

  Uri get _base {
    final base = tryNormalizeEndpoint(endpoint);
    if (base == null) {
      throw SummarizationException(
        endpoint.trim().isEmpty
            ? L10n.current.localServerNoAddress
            : L10n.current.localServerBadAddress(endpoint),
      );
    }
    return base;
  }

  Uri _url(Uri base, String path) => base.replace(path: '${base.path}$path');

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
  };

  /// Runs [send] with the injected client, or with a short-lived one.
  Future<http.Response> _send(
    Future<http.Response> Function(http.Client client) send,
    Duration timeout,
    Uri base,
  ) async {
    final client = _client ?? http.Client();
    try {
      return await send(client).timeout(timeout);
    } on TimeoutException {
      throw SummarizationException(
        L10n.current.localServerTimeout('$base', _describe(timeout)),
      );
    } on TlsException {
      // http.Client passes TLS failures through unwrapped. The usual cause
      // is an https:// address for a server that only speaks plain HTTP.
      throw SummarizationException(L10n.current.localServerTls('$base'));
    } on SocketException {
      throw SummarizationException(_unreachable(base));
    } on http.ClientException {
      throw SummarizationException(_unreachable(base));
    } finally {
      if (_client == null) client.close();
    }
  }

  static String _unreachable(Uri base) =>
      L10n.current.localServerUnreachable('$base');

  static String _describe(Duration duration) => duration.inSeconds >= 60
      ? L10n.current.durationMinutes(duration.inMinutes)
      : L10n.current.durationSeconds(duration.inSeconds);

  /// Lists the models the server offers. Tries the OpenAI `/v1/models`
  /// route first, then Ollama's `/api/tags`.
  Future<List<String>> listModels() async {
    final base = _base;

    final openAi = await _send(
      (client) => client.get(_url(base, '/v1/models'), headers: _headers),
      connectTimeout,
      base,
    );
    _throwIfUnauthorized(openAi, base);
    if (openAi.statusCode == 200) {
      final ids = _readList(openAi.body, 'data', 'id');
      if (ids != null) return ids;
    }

    final ollama = await _send(
      (client) => client.get(_url(base, '/api/tags'), headers: _headers),
      connectTimeout,
      base,
    );
    _throwIfUnauthorized(ollama, base);
    if (ollama.statusCode == 200) {
      final names = _readList(ollama.body, 'models', 'name');
      if (names != null) return names;
    }

    throw SummarizationException(
      L10n.current.localServerNoModelList('$base', '${openAi.statusCode}'),
    );
  }

  static List<String>? _readList(String body, String listKey, String field) {
    try {
      final data = jsonDecode(body);
      if (data is! Map<String, dynamic>) return null;
      final items = data[listKey];
      if (items is! List) return null;
      final names = <String>[];
      for (final item in items) {
        if (item is Map && item[field] is String) {
          final name = item[field] as String;
          if (!names.contains(name)) names.add(name);
        }
      }
      return names;
    } on FormatException {
      return null;
    }
  }

  /// Whether [models] includes [name]. Ollama lists `llama3.2:latest` but
  /// also runs plain `llama3.2`, so an untagged name matches `:latest`.
  static bool _offers(List<String> models, String name) =>
      models.contains(name) ||
      (!name.contains(':') && models.contains('$name:latest'));

  static void _throwIfUnauthorized(http.Response response, Uri base) {
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw SummarizationException(
        L10n.current.localServerRefused('$base', '${response.statusCode}'),
      );
    }
  }

  /// Checks that the server answers and, when a model is set, that it
  /// offers it. Never throws.
  Future<ConnectionTestResult> testConnection() async {
    try {
      final models = await listModels();
      final base = _base;
      if (models.isEmpty) {
        return ConnectionTestResult(
          success: false,
          message: L10n.current.localServerNoModels('$base'),
        );
      }
      if (model.isNotEmpty && !_offers(models, model)) {
        return ConnectionTestResult(
          success: false,
          models: models,
          message: L10n.current.localServerModelMissing('$base', model),
        );
      }
      return ConnectionTestResult(
        success: true,
        models: models,
        message: L10n.current.localServerConnected('$base', models.length),
      );
    } on SummarizationException catch (e) {
      return ConnectionTestResult(success: false, message: e.message);
    } catch (e) {
      // The settings screen waits on this result, so nothing may escape.
      return ConnectionTestResult(
        success: false,
        message: L10n.current.localServerTestFailed('$e'),
      );
    }
  }

  @override
  Future<String> summarize({required String content, required String query}) =>
      _chat(
        system: SummarizationPrompt.system,
        user: SummarizationPrompt.user(query: query, content: content),
        maxTokens: maxTokens,
        temperature: 0.2,
      );

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
  }) => _chat(
    system: system,
    user: user,
    maxTokens: maxTokens,
    temperature: temperature,
  );

  Future<String> _chat({
    required String system,
    required String user,
    required int maxTokens,
    required double temperature,
  }) async {
    final base = _base;
    if (model.trim().isEmpty) {
      throw SummarizationException(L10n.current.localServerChooseModel);
    }

    final body = jsonEncode({
      'model': model,
      'messages': [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ],
      'max_tokens': maxTokens,
      'temperature': temperature,
      'stream': false,
    });

    final response = await _send(
      (client) => client.post(
        _url(base, '/v1/chat/completions'),
        headers: _headers,
        body: body,
      ),
      requestTimeout,
      base,
    );

    _throwIfUnauthorized(response, base);
    if (response.statusCode == 404) {
      throw SummarizationException(
        L10n.current.localServerCouldNotRun(
          '$base',
          model,
          _errorText(response),
        ),
      );
    }
    if (response.statusCode != 200) {
      throw SummarizationException(
        L10n.current.localServerFailed(
          '${response.statusCode}',
          _errorText(response),
        ),
      );
    }

    final summary = _readCompletion(response.body);
    if (summary == null) {
      throw SummarizationException(L10n.current.localServerUnreadable);
    }
    final cleaned = SummarizationPrompt.cleanReply(summary);
    if (cleaned.isEmpty) {
      throw SummarizationException(L10n.current.localServerEmptySummary);
    }
    return cleaned;
  }

  static String? _readCompletion(String body) {
    try {
      final data = jsonDecode(body);
      if (data is! Map<String, dynamic>) return null;
      final choices = data['choices'];
      if (choices is! List || choices.isEmpty) return null;
      final first = choices.first;
      if (first is! Map) return null;
      final message = first['message'];
      if (message is Map && message['content'] is String) {
        return message['content'] as String;
      }
      return null;
    } on FormatException {
      return null;
    }
  }

  /// The server's own error text: OpenAI-style `{"error": {"message"}}`,
  /// Ollama's `{"error": "..."}`, or the raw body.
  static String _errorText(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map) {
        final error = data['error'];
        if (error is String) return error;
        if (error is Map && error['message'] is String) {
          return error['message'] as String;
        }
      }
    } on FormatException {
      // Not JSON; fall through to the raw body.
    }
    final text = response.body.trim();
    if (text.isEmpty) return L10n.current.localServerNoDetails;
    return text.length <= 200 ? text : '${text.substring(0, 200)}...';
  }
}
