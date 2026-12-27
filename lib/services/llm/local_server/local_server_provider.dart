import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../prompt/large_model_prompt.dart';
import '../summarization_provider.dart';
import 'chat_request.dart';
import 'connection_test_result.dart';
import 'local_server_address.dart';
import 'local_server_api.dart';
import 'local_server_models.dart';
import 'local_server_reply.dart';
import 'test_server.dart';

class LocalServerProvider implements SummarizationProvider {
  final String endpoint;
  final String model;
  final String apiKey;
  final Duration connectTimeout;
  final Duration requestTimeout;
  final http.Client? _client;

  LocalServerProvider({
    required this.endpoint,
    required this.model,
    this.apiKey = '',
    this._client,
    this.connectTimeout = const Duration(seconds: 8),
    this.requestTimeout = const Duration(minutes: 3),
  });

  @override
  String get id =>
      'server:${tryLocalServerAddress(endpoint) ?? endpoint}:$model';

  @override
  String get displayName => model;

  Future<List<String>> listModels() async =>
      loadServerModels(_api(), connectTimeout);

  Future<ConnectionTestResult> testConnection() =>
      testServer(_api, model: model, timeout: connectTimeout);

  @override
  Future<String> summarize({
    required String content,
    required String query,
    String written = '',
    bool isShort = false,
    ValueChanged<String>? onText,
  }) {
    final prompt = largeModelPrompt(
      question: query,
      content: content,
      written: written,
      isShort: isShort,
    );
    return complete(
      system: prompt.system,
      user: prompt.user,
      maxTokens: 1500,
      temperature: 0.2,
      onText: onText,
    );
  }

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
    ValueChanged<String>? onText,
  }) async {
    final api = _api();
    final response = await api.post(
      '/v1/chat/completions',
      chatRequest(
        model: model,
        system: system,
        user: user,
        maxTokens: maxTokens,
        temperature: temperature,
        isLive: onText != null,
      ),
      timeout: requestTimeout,
      onText: onText,
    );
    return readServerReply(response, base: api.base, model: model);
  }

  LocalServerApi _api() => LocalServerApi(
    base: localServerAddress(endpoint),
    apiKey: apiKey,
    client: _client,
  );
}
