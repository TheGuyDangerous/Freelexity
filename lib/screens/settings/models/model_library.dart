import '../../../services/llm/llm_settings.dart';
import '../../../services/llm/on_device/catalog/curated_model.dart';
import '../../../services/llm/on_device/catalog/model_catalog.dart';
import '../../../services/llm/on_device/device_memory.dart';
import '../../../services/llm/on_device/speed/model_speed_store.dart';
import '../../../services/llm/on_device/storage/model_store.dart';
import '../../../services/llm/on_device/storage/stored_model.dart';
import '../../../utils/safe_change_notifier.dart';
import 'ram_fit.dart';

class ModelLibrary extends SafeChangeNotifier {
  final ModelStore store;
  final DeviceMemory _memory;
  final LlmSettingsStore settings;
  final ModelSpeedStore speedStore = const ModelSpeedStore();

  List<StoredModel> _storedModels = const [];
  Map<String, int> _partialBytes = const {};
  Map<String, double> _speeds = const {};
  int _usedBytes = 0;
  MemoryInfo? _memoryInfo;
  String? _selectedFile;
  bool _isLoaded = false;

  ModelLibrary({
    ModelStore? store,
    DeviceMemory? memory,
    LlmSettingsStore? settings,
  }) : store = store ?? ModelStore(),
       _memory = memory ?? DeviceMemory(),
       settings = settings ?? LlmSettingsStore();

  bool get isLoaded => _isLoaded;
  List<StoredModel> get storedModels => _storedModels;
  List<StoredModel> get importedModels =>
      _storedModels.where((model) => model.isImported).toList();
  int get usedBytes => _usedBytes;
  MemoryInfo? get memoryInfo => _memoryInfo;
  String? get selectedFile => _selectedFile;

  StoredModel? storedFor(CuratedModel model) => _storedModels
      .where((stored) => stored.fileName == model.fileName)
      .firstOrNull;

  int partialBytesOf(CuratedModel model) => _partialBytes[model.fileName] ?? 0;

  bool isSelected(StoredModel model) => model.fileName == _selectedFile;

  double? speedOf(StoredModel model) => _speeds[model.fileName];

  RamFit ramFit(int ramBytes) => ramFitOf(ramBytes, _memoryInfo);

  Future<void> refresh() async {
    final storedModels = await store.list();
    final usedBytes = await store.usedBytes();
    final memoryInfo = await _memory.read();
    final savedSettings = await settings.load();
    final speeds = await speedStore.all();
    final partialBytes = {
      for (final model in curatedModels)
        model.fileName: (await store.partsOf(model)).receivedBytes,
    };

    _storedModels = storedModels;
    _usedBytes = usedBytes;
    _memoryInfo = memoryInfo;
    _selectedFile = savedSettings.onDeviceModelFile;
    _speeds = speeds;
    _partialBytes = partialBytes;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> selectFile(String fileName) async {
    final saved = await settings.load();
    await settings.save(saved.copyWith(onDeviceModelFile: fileName));
    _selectedFile = fileName;
  }

  void rememberSpeed(String fileName, double tokensPerSecond) {
    _speeds = {..._speeds, fileName: tokensPerSecond};
  }
}
