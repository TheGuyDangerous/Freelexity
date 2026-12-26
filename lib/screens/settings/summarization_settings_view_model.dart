import '../../services/llm/llm_settings.dart';
import '../../services/llm/local_server_provider.dart';
import '../../services/llm/on_device/model_store.dart';
import '../../services/llm/on_device/on_device_support.dart';
import '../../utils/safe_change_notifier.dart';
import 'server_connection_test.dart';

export 'server_connection_test.dart' show ServerProviderFactory;

class SummarizationSettingsViewModel extends SafeChangeNotifier {
  final LlmSettingsStore _store;
  final ModelStore _modelStore;
  final ServerConnectionTest _connectionTest;
  final bool onDeviceSupported;

  LlmSettings _settings = const LlmSettings();
  StoredModel? _onDeviceModel;
  bool _isLoaded = false;

  SummarizationSettingsViewModel({
    LlmSettingsStore? store,
    ModelStore? modelStore,
    ServerProviderFactory? createServer,
    bool? onDeviceSupported,
  }) : _store = store ?? LlmSettingsStore(),
       _modelStore = modelStore ?? ModelStore(),
       _connectionTest = ServerConnectionTest(createServer: createServer),
       onDeviceSupported = onDeviceSupported ?? onDeviceInferenceSupported();

  LlmSettings get settings => _settings;
  bool get isLoaded => _isLoaded;
  bool get isTesting => _connectionTest.isRunning;
  ConnectionTestResult? get testResult => _connectionTest.result;
  List<String> get serverModels => _connectionTest.models;
  StoredModel? get onDeviceModel => _onDeviceModel;

  Future<void> load() async {
    _settings = await _store.load();
    _onDeviceModel = await _findOnDeviceModel();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> refreshOnDeviceModel() async {
    final file = (await _store.load()).onDeviceModelFile;
    _settings = _settings.copyWith(
      onDeviceModelFile: file,
      clearOnDeviceModel: file == null,
    );
    _onDeviceModel = await _findOnDeviceModel();
    notifyListeners();
  }

  Future<StoredModel?> _findOnDeviceModel() async {
    final file = _settings.onDeviceModelFile;
    if (file == null) return null;
    final models = await _modelStore.list();
    return models.where((model) => model.fileName == file).firstOrNull;
  }

  Future<void> setProvider(SummarizationProviderType provider) =>
      _update(_settings.copyWith(provider: provider));

  Future<void> setServerEndpoint(String endpoint) {
    _connectionTest.clearResult();
    return _update(_settings.copyWith(serverEndpoint: endpoint.trim()));
  }

  Future<void> setServerModel(String model) =>
      _update(_settings.copyWith(serverModel: model.trim()));

  Future<void> setServerApiKey(String apiKey) {
    _connectionTest.clearResult();
    return _update(_settings.copyWith(serverApiKey: apiKey.trim()));
  }

  Future<void> testConnection() async {
    if (isTesting) return;
    final result = await _connectionTest.run(
      _settings,
      onStarted: notifyListeners,
    );
    if (_settings.serverModel.isEmpty && result.models.isNotEmpty) {
      await _update(_settings.copyWith(serverModel: result.models.first));
    }
    notifyListeners();
  }

  Future<void> _update(LlmSettings settings) async {
    _settings = settings;
    notifyListeners();
    await _store.save(settings);
  }
}
