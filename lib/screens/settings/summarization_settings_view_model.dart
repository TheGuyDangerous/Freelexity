import 'package:flutter/foundation.dart';

import '../../services/llm/llm_settings.dart';
import '../../services/llm/local_server_provider.dart';
import '../../services/llm/on_device/model_store.dart';
import '../../services/llm/on_device/on_device_support.dart';

/// Builds the server provider used for connection tests.
typedef ServerProviderFactory = LocalServerProvider Function(
    LlmSettings settings);

/// State and actions for the summarization settings screen. Every change
/// is saved at once, so there is nothing to lose by leaving the screen.
class SummarizationSettingsViewModel extends ChangeNotifier {
  SummarizationSettingsViewModel({
    LlmSettingsStore? store,
    ModelStore? modelStore,
    ServerProviderFactory? createServer,
    bool? onDeviceSupported,
  })  : _store = store ?? LlmSettingsStore(),
        _modelStore = modelStore ?? ModelStore(),
        _createServer = createServer ?? _defaultServer,
        onDeviceSupported = onDeviceSupported ?? onDeviceInferenceSupported();

  final LlmSettingsStore _store;
  final ModelStore _modelStore;
  final ServerProviderFactory _createServer;

  /// False on a 32-bit phone, which has no llama.cpp in its APK.
  final bool onDeviceSupported;

  static LocalServerProvider _defaultServer(LlmSettings settings) =>
      LocalServerProvider(
        endpoint: settings.serverEndpoint,
        model: settings.serverModel,
        apiKey: settings.serverApiKey,
      );

  LlmSettings _settings = const LlmSettings();
  bool _loaded = false;
  bool _testing = false;
  ConnectionTestResult? _testResult;
  List<String> _serverModels = const [];
  StoredModel? _onDeviceModel;
  bool _disposed = false;

  LlmSettings get settings => _settings;
  bool get isLoaded => _loaded;
  bool get isTesting => _testing;
  ConnectionTestResult? get testResult => _testResult;

  /// Models the server listed in the last successful test.
  List<String> get serverModels => _serverModels;

  /// The selected on-device model, if its file is in the library.
  StoredModel? get onDeviceModel => _onDeviceModel;

  Future<void> load() async {
    _settings = await _store.load();
    await _resolveOnDeviceModel();
    _loaded = true;
    _notify();
  }

  /// Re-reads the on-device selection, for example after the model
  /// manager changed it.
  Future<void> refreshOnDeviceModel() async {
    final file = (await _store.load()).onDeviceModelFile;
    _settings = file == null
        ? _settings.copyWith(clearOnDeviceModel: true)
        : _settings.copyWith(onDeviceModelFile: file);
    await _resolveOnDeviceModel();
    _notify();
  }

  Future<void> _resolveOnDeviceModel() async {
    final file = _settings.onDeviceModelFile;
    _onDeviceModel = null;
    if (file == null) return;
    for (final model in await _modelStore.list()) {
      if (model.fileName == file) _onDeviceModel = model;
    }
  }

  Future<void> setProvider(SummarizationProviderType provider) =>
      _update(_settings.copyWith(provider: provider));

  Future<void> setServerEndpoint(String endpoint) {
    _testResult = null;
    return _update(_settings.copyWith(serverEndpoint: endpoint.trim()));
  }

  Future<void> setServerModel(String model) =>
      _update(_settings.copyWith(serverModel: model.trim()));

  Future<void> setServerApiKey(String apiKey) {
    _testResult = null;
    return _update(_settings.copyWith(serverApiKey: apiKey.trim()));
  }

  /// Tests the server. When no model is chosen yet, picks the first one
  /// the server lists.
  Future<void> testConnection() async {
    if (_testing) return;
    _testing = true;
    _testResult = null;
    _notify();

    final result = await _createServer(_settings).testConnection();
    _testing = false;
    _testResult = result;
    if (result.models.isNotEmpty) _serverModels = result.models;
    if (_settings.serverModel.isEmpty && result.models.isNotEmpty) {
      await _update(_settings.copyWith(serverModel: result.models.first));
    }
    _notify();
  }

  Future<void> _update(LlmSettings settings) async {
    _settings = settings;
    _notify();
    await _store.save(settings);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
