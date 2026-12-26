import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../l10n/l10n.dart';
import '../../services/llm/llm_settings.dart';
import '../../services/llm/on_device/device_memory.dart';
import '../../services/llm/on_device/gguf_file_picker.dart';
import '../../services/llm/on_device/model_catalog.dart';
import '../../services/llm/on_device/model_downloader.dart';
import '../../services/llm/on_device/model_downloads.dart';
import '../../services/llm/on_device/model_speed_store.dart';
import '../../services/llm/on_device/model_store.dart';
import '../../services/llm/on_device/on_device_model_host.dart';
import '../../services/llm/summarization_provider.dart';

export '../../services/llm/on_device/model_downloads.dart' show DownloadState;

/// Whether a model's RAM need fits this device.
enum RamFit { unknown, fits, tight, tooLarge }

/// State and actions for the on-device model manager screen.
class ModelManagerViewModel extends ChangeNotifier {
  ModelManagerViewModel({
    ModelStore? store,
    ModelDownloader? downloader,
    ModelDownloads? downloads,
    OnDeviceModelHost? host,
    DeviceMemory? memory,
    LlmSettingsStore? settings,
    GgufFilePicker? picker,
    ModelSpeedStore speeds = const ModelSpeedStore(),
  }) : _speedStore = speeds,
       _store = store ?? ModelStore(),
       _host = host ?? OnDeviceModelHost.instance,
       _memory = memory ?? DeviceMemory(),
       _settings = settings ?? LlmSettingsStore(),
       _picker = picker ?? const PlatformGgufFilePicker() {
    _downloads =
        downloads ??
        (downloader == null
            ? ModelDownloads.instance
            : ModelDownloads(downloader: downloader, settings: _settings));
    _downloads.addListener(_notify);
    _host.addListener(_onHostChanged);
  }

  final ModelStore _store;
  final OnDeviceModelHost _host;
  final DeviceMemory _memory;
  final LlmSettingsStore _settings;
  final GgufFilePicker _picker;
  final ModelSpeedStore _speedStore;

  /// The app's downloads: they go on when this screen is closed.
  late final ModelDownloads _downloads;
  Map<String, double> _speeds = const {};
  bool _wasGenerating = false;

  final Map<String, int> _partial = {};
  List<StoredModel> _stored = const [];
  int _usedBytes = 0;
  MemoryInfo? _memoryInfo;
  String? _selectedFile;
  bool _loaded = false;
  bool _importing = false;
  bool _disposed = false;
  String? _message;

  /// False until the first [refresh] finishes.
  bool get isLoaded => _loaded;
  List<StoredModel> get storedModels => _stored;
  List<StoredModel> get importedModels =>
      _stored.where((m) => m.isImported).toList();
  int get usedBytes => _usedBytes;
  MemoryInfo? get memoryInfo => _memoryInfo;
  String? get selectedFile => _selectedFile;
  bool get isImporting => _importing;

  ModelLoadState get loadState => _host.state;
  bool get isGenerating => _host.isGenerating;
  String? get loadError => _host.error;

  /// File name of the model in memory (or loading), if any.
  String? get hostModelFile {
    final path = _host.modelPath;
    return path == null ? null : p.basename(path);
  }

  /// A one-off message for a snackbar; reading it clears it.
  String? takeMessage() {
    final message = _message;
    _message = null;
    return message;
  }

  StoredModel? storedFor(CuratedModel model) {
    for (final stored in _stored) {
      if (stored.fileName == model.fileName) return stored;
    }
    return null;
  }

  DownloadState? downloadOf(CuratedModel model) => _downloads.stateOf(model);

  /// Bytes kept from an interrupted download of [model].
  int partialBytesOf(CuratedModel model) => _partial[model.fileName] ?? 0;

  bool isSelected(StoredModel model) => model.fileName == _selectedFile;

  /// How fast [model] last wrote a reply on this phone, in tokens per
  /// second, or null before its first one.
  double? speedOf(StoredModel model) => _speeds[model.fileName];

  bool isInMemory(StoredModel model) =>
      hostModelFile == model.fileName && _host.state == ModelLoadState.loaded;

  RamFit ramFit(int ramBytes) {
    final info = _memoryInfo;
    if (info == null) return RamFit.unknown;
    if (ramBytes > info.totalBytes * 0.8) return RamFit.tooLarge;
    if (ramBytes > info.availableBytes) return RamFit.tight;
    return RamFit.fits;
  }

  Future<void> refresh() async {
    final stored = await _store.list();
    final used = await _store.usedBytes();
    final memory = await _memory.read();
    final settings = await _settings.load();
    final speeds = await _speedStore.all();
    final partial = <String, int>{};
    for (final model in curatedModels) {
      final bytes = await _store.partialBytes(model.fileName);
      if (bytes > 0) partial[model.fileName] = bytes;
    }

    _stored = stored;
    _usedBytes = used;
    _memoryInfo = memory;
    _selectedFile = settings.onDeviceModelFile;
    _speeds = speeds;
    _partial
      ..clear()
      ..addAll(partial);
    _loaded = true;
    _notify();
  }

  /// Downloads [model] (resuming a stopped download) and selects it when
  /// no model is selected yet. The download goes on when the screen closes.
  Future<void> download(CuratedModel model) async {
    final outcome = await _downloads.start(
      model,
      resumeFrom: partialBytesOf(model),
    );
    _message = outcome.message;
    if (!_disposed) await refresh();
  }

  void cancelDownload(CuratedModel model) => _downloads.pause(model);

  Future<void> select(StoredModel model) async {
    await _select(model.fileName);
    _message = L10n.current.modelsSelected(model.displayName);
    _notify();
  }

  Future<void> _select(String fileName) async {
    final settings = await _settings.load();
    await _settings.save(settings.copyWith(onDeviceModelFile: fileName));
    _selectedFile = fileName;
  }

  Future<void> delete(StoredModel model) async {
    if (hostModelFile == model.fileName) await _host.unload();
    await _store.delete(model.fileName);
    await _speedStore.remove(model.fileName);
    if (_selectedFile == model.fileName) {
      final settings = await _settings.load();
      await _settings.save(settings.copyWith(clearOnDeviceModel: true));
    }
    _message = L10n.current.modelsDeleted(model.displayName);
    await refresh();
  }

  Future<void> importModel() async {
    if (_importing) return;
    _importing = true;
    _notify();
    try {
      final picked = await _picker.pick();
      if (picked != null) {
        final stored = await _store.import(
          picked.path,
          deleteSource: picked.isTemporaryCopy,
        );
        if (_selectedFile == null) await _select(stored.fileName);
        _message = L10n.current.modelsImported(stored.fileName);
      }
    } on SummarizationException catch (e) {
      _message = e.message;
    } catch (e) {
      _message = L10n.current.modelsImportFailed('$e');
    } finally {
      _importing = false;
    }
    await refresh();
  }

  Future<void> load(StoredModel model) async {
    try {
      await _host.load(model.path);
      _message = L10n.current.modelsLoaded(model.displayName);
    } on SummarizationException catch (e) {
      _message = e.message;
    }
    _notify();
  }

  Future<void> unload() async {
    await _host.unload();
    _message = L10n.current.modelsUnloaded;
    _notify();
  }

  void _onHostChanged() {
    final finished = _wasGenerating && !_host.isGenerating;
    _wasGenerating = _host.isGenerating;
    final file = hostModelFile;
    final speed = _host.lastTokensPerSecond;
    // A reply was just written: show its speed (the host saves it too).
    if (finished && file != null && speed != null) {
      _speeds = {..._speeds, file: speed};
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Detaches from the app's downloads, which go on, and from the shared
  /// model host.
  @override
  void dispose() {
    _disposed = true;
    _downloads.removeListener(_notify);
    _host.removeListener(_onHostChanged);
    super.dispose();
  }
}
