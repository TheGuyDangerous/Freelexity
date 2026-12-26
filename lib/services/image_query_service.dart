import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';
import 'image_query_errors.dart';
import 'image_query_request.dart';
import 'image_query_text.dart';
import 'llm/llm_settings.dart';
import 'vision_target.dart';

export 'image_query_errors.dart'
    show ImageQueryException, MissingGroqApiKeyException;

class ImageQueryService {
  static const String defaultModel = 'qwen/qwen3.8-27b';
  static final Uri endpoint = Uri.parse(
    'https://api.groq.com/openai/v1/chat/completions',
  );

  final http.Client? _client;
  final Future<String?> Function() _readApiKey;
  final Future<LlmSettings> Function() _readLlmSettings;
  final String model;
  final Duration timeout;

  ImageQueryService({
    this._client,
    Future<String?> Function()? readApiKey,
    Future<LlmSettings> Function()? readLlmSettings,
    this.model = defaultModel,
    this.timeout = const Duration(seconds: 30),
  }) : _readApiKey = readApiKey ?? _savedApiKey,
       _readLlmSettings = readLlmSettings ?? LlmSettingsStore().load;

  static Future<String?> _savedApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('groqApiKey');
  }

  Future<String> _apiKey() async => (await _readApiKey())?.trim() ?? '';

  Future<bool> hasApiKey() async => (await _apiKey()).isNotEmpty;

  Future<bool> canDescribe() async => await _target() != null;

  Future<VisionTarget?> _target() async {
    final apiKey = await _apiKey();
    if (apiKey.isEmpty) {
      return VisionTarget.localServer(await _readLlmSettings());
    }
    return VisionTarget(
      url: endpoint,
      model: model,
      apiKey: apiKey,
      isLocal: false,
    );
  }

  Future<String> describe(
    Uint8List bytes, {
    String mimeType = 'image/jpeg',
  }) async {
    final target = await _target();
    if (target == null) throw const MissingGroqApiKeyException();

    final request = imageQueryRequest(target, bytes, mimeType);
    final response = await _send(target, request);
    if (response.statusCode != 200) {
      throw ImageQueryException(
        failedRequestMessage(target, response.statusCode),
      );
    }
    final query = cleanImageQuery(imageQueryAnswer(response.body));
    if (query.isEmpty) {
      throw ImageQueryException(L10n.current.photoSearchNothingFound);
    }
    return query;
  }

  Future<http.Response> _send(VisionTarget target, String request) async {
    final client = _client ?? http.Client();
    try {
      return await client
          .post(target.url, headers: target.headers, body: request)
          .timeout(target.isLocal ? timeout * 3 : timeout);
    } on TimeoutException {
      throw ImageQueryException(L10n.current.photoSearchTimeout);
    } on Exception {
      throw ImageQueryException(unreachableMessage(target));
    } finally {
      if (_client == null) client.close();
    }
  }
}
