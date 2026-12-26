import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../l10n/l10n.dart';
import '../../services/llm/llm_settings.dart';
import '../../services/llm/on_device/device_memory.dart';
import '../../services/llm/on_device/gguf_file_picker.dart';
import '../../services/llm/on_device/model_catalog.dart';
import '../../services/llm/on_device/model_downloader.dart';
import '../../services/llm/on_device/model_speed_store.dart';
import '../../services/llm/on_device/model_store.dart';
import '../../services/llm/on_device/on_device_model_host.dart';
import '../../services/llm/summarization_provider.dart';

/// Progress of one running download.
class DownloadState {
  const DownloadState({
    required this.receivedBytes,
    required this.totalBytes,
    this.verifying = false,
  });

  final int receivedBytes;
  final int totalBytes;

  /// True once all bytes are in and the checksum is being computed.
  final bool verifying;

  double get fraction => totalBytes == 0 ? 0 : receivedBytes / totalBytes;
}

/// Whether a model's RAM need fits this device.
enum RamFit { unknown, fits, tight, tooLarge }

/// State and actions for the on-device model manager screen.
class ModelManagerViewModel extends ChangeNotifier {
  ModelManagerViewModel({
    ModelStore? store,
    ModelDownloader? downloader,
    OnDeviceModelHost? host,
    DeviceMemory? memory,
    LlmSettingsStore? settings,
    GgufFilePicker? picker,
    ModelSpeedStore speeds = const ModelSpeedStore(),
  })  : _speedStore = speeds,
        _store = store ?? ModelStore(),
        _host = host ?? OnDeviceModelHost.instance,
        _memory = memory ?? DeviceMemory(),
        _settings = settings ?? LlmSettingsStore(),
        _picker = picker ?? const PlatformGgufFilePicker() {
    _downloader = downloader ?? ModelDownloader(store: _store);
    _host.addListener(_onHostChanged);
  }

  final ModelStore _store;
  final OnDeviceModelHost _host;
  final DeviceMemory _memory;
  final LlmSettingsStore _settings;
  final GgufFilePicker _picker;
  final ModelSpeedStore _speedStore;
  late final ModelDownloader _downloader;
  Map<String, double> _speeds = const {};
  bool _wasGenerating = false;

  final Map<String, DownloadState> _downloads = {};
  final Map<String, DownloadCancelToken> _tokens = {};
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

  DownloadState? downloadOf(CuratedModel model) => _downloads[model.id];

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

  Future<void> download(CuratedModel model) async {
    if (_downloads.containsKey(model.id)) return;
    final token = DownloadCancelToken();
    _tokens[model.id] = token;
    _downloads[model.id] = DownloadState(
        receivedBytes: partialBytesOf(model), totalBytes: model.sizeBytes);
    _notify();

    var lastShown = 0;
    try {
      final stored = await _downloader.download(
        model,
        cancelToken: token,
        onProgress: (received, total) {
          final done = received >= total;
          // Redraw about every half percent, not for every 64 KB chunk.
          if (!done && received - lastShown < total ~/ 200) return;
          lastShown = received;
          _downloads[model.id] = DownloadState(
              receivedBytes: received, totalBytes: total, verifying: done);
          _notify();
        },
      );
      if (_selectedFile == null) await _select(stored.fileName);
      _message = L10n.current.modelsReady(model.name);
    } on DownloadCancelledException {
      _message = L10n.current.modelsDownloadPaused;
    } on ModelDownloadException catch (e) {
      _message = e.message;
    } catch (e) {
      _message = L10n.current.modelsDownloadFailed('$e');
    } finally {
      _downloads.remove(model.id);
      _tokens.remove(model.id);
    }
    if (!_disposed) await refresh();
  }

  void cancelDownload(CuratedModel model) => _tokens[model.id]?.cancel();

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
        final stored = await _store.import(picked.path,
            deleteSource: picked.isTemporaryCopy);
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

  /// Stops running downloads (they resume next time) and detaches from the
  /// shared model host.
  @override
  void dispose() {
    _disposed = true;
    for (final token in _tokens.values) {
      token.cancel();
    }
    _host.removeListener(_onHostChanged);
    super.dispose();
  }
}
