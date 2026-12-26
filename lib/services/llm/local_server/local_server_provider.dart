import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'connection_test_result.dart';
import 'local_server_address.dart';
import 'local_server_api.dart';
import 'local_server_models.dart';
import 'local_server_reply.dart';

class LocalServerProvider implements SummarizationProvider {
  final String endpoint;
  final String model;
  final String apiKey;
  final Duration connectTimeout;
  final Duration requestTimeout;
  final int maxTokens;
  final http.Client? _client;

  LocalServerProvider({
    required this.endpoint,
    required this.model,
    this.apiKey = '',
    this._client,
    this.connectTimeout = const Duration(seconds: 8),
    this.requestTimeout = const Duration(minutes: 3),
    this.maxTokens = 1000,
  });

  static Uri? tryNormalizeEndpoint(String endpoint) =>
      tryLocalServerAddress(endpoint);

  @override
  String get id =>
      'server:${tryLocalServerAddress(endpoint) ?? endpoint}:$model';

  @override
  String get displayName => model;

  Future<List<String>> listModels() async =>
      loadServerModels(_api(), connectTimeout);

  Future<ConnectionTestResult> testConnection() async {
    try {
      final api = _api();
      final models = await loadServerModels(api, connectTimeout);
      return checkServerModels(models, base: api.base, wanted: model);
    } on SummarizationException catch (e) {
      return ConnectionTestResult(success: false, message: e.message);
    } catch (e) {
      return ConnectionTestResult(
        success: false,
        message: L10n.current.localServerTestFailed('$e'),
      );
    }
  }

  @override
  Future<String> summarize({
    required String content,
    required String query,
    ValueChanged<String>? onText,
  }) => complete(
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
  }) async {
    final api = _api();
    if (model.trim().isEmpty) {
      throw SummarizationException(L10n.current.localServerChooseModel);
    }
    final response = await api.post('/v1/chat/completions', {
      'model': model,
      'messages': [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ],
      'max_tokens': maxTokens,
      'temperature': temperature,
      'stream': false,
    }, timeout: requestTimeout);
    return readServerReply(response, base: api.base, model: model);
  }

  LocalServerApi _api() => LocalServerApi(
    base: localServerAddress(endpoint),
    apiKey: apiKey,
    client: _client,
  );
}
