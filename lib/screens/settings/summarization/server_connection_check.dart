import 'package:flutter/foundation.dart';

import '../../../services/llm/llm_settings.dart';
import '../../../services/llm/local_server/connection_test_result.dart';
import '../../../services/llm/local_server/local_server_provider.dart';

typedef ServerProviderFactory = LocalServerProvider Function(
  LlmSettings settings,
);

class ServerConnectionCheck {
  final ServerProviderFactory _createServer;

  bool _isRunning = false;
  ConnectionTestResult? _result;
  List<String> _models = const [];

  ServerConnectionCheck({ServerProviderFactory? createServer})
    : _createServer = createServer ?? _defaultServer;

  bool get isRunning => _isRunning;
  ConnectionTestResult? get result => _result;
  List<String> get models => _models;

  static LocalServerProvider _defaultServer(LlmSettings settings) {
    return LocalServerProvider(
      endpoint: settings.serverEndpoint,
      model: settings.serverModel,
      apiKey: settings.serverApiKey,
    );
  }

  void clearResult() => _result = null;

  Future<ConnectionTestResult> run(
    LlmSettings settings, {
    required VoidCallback onStarted,
  }) async {
    _isRunning = true;
    _result = null;
    onStarted();

    final result = await _createServer(settings).testConnection();
    _isRunning = false;
    _result = result;
    if (result.models.isNotEmpty) _models = result.models;
    return result;
  }
}
