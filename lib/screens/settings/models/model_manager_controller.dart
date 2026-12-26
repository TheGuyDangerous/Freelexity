import 'package:path/path.dart' as p;

import '../../../services/llm/on_device/catalog/curated_model.dart';
import '../../../services/llm/on_device/downloads/download_state.dart';
import '../../../services/llm/on_device/downloads/model_downloads.dart';
import '../../../services/llm/on_device/model_loader.dart';
import '../../../services/llm/on_device/on_device_model_host.dart';
import '../../../services/llm/on_device/storage/gguf_file_picker.dart';
import '../../../services/llm/on_device/storage/stored_model.dart';
import 'model_library.dart';

class ModelManagerController extends ModelLibrary {
  final OnDeviceModelHost host;
  final GgufFilePicker picker;
  final ModelDownloads _downloads;

  bool _isImporting = false;
  bool _wasGenerating = false;
  String? _message;

  ModelManagerController({
    super.store,
    super.memory,
    super.settings,
    ModelDownloads? downloads,
    OnDeviceModelHost? host,
    GgufFilePicker? picker,
  }) : _downloads = downloads ?? ModelDownloads.instance,
       host = host ?? OnDeviceModelHost.instance,
       picker = picker ?? const PlatformGgufFilePicker() {
    _downloads.addListener(notifyListeners);
    this.host.addListener(_onHostChanged);
  }

  bool get isImporting => _isImporting;
  ModelLoadState get loadState => host.state;
  bool get isGenerating => host.isGenerating;
  String? get loadError => host.error;

  String? get hostModelFile {
    final path = host.modelPath;
    return path == null ? null : p.basename(path);
  }

  bool isInMemory(StoredModel model) =>
      hostModelFile == model.fileName && loadState == ModelLoadState.loaded;

  DownloadState? downloadOf(CuratedModel model) => _downloads.stateOf(model);

  Future<void> download(CuratedModel model) async {
    final outcome = await _downloads.start(
      model,
      resumeFrom: partialBytesOf(model),
    );
    _message = outcome.message;
    if (!isDisposed) await refresh();
  }

  void cancelDownload(CuratedModel model) => _downloads.pause(model);

  void setImporting(bool value) {
    _isImporting = value;
    notifyListeners();
  }

  void showMessage(String message) {
    _message = message;
    notifyListeners();
  }

  String? takeMessage() {
    final message = _message;
    _message = null;
    return message;
  }

  void _onHostChanged() {
    final hasFinished = _wasGenerating && !host.isGenerating;
    _wasGenerating = host.isGenerating;
    final file = hostModelFile;
    final speed = host.lastTokensPerSecond;
    if (hasFinished && file != null && speed != null) {
      rememberSpeed(file, speed);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _downloads.removeListener(notifyListeners);
    host.removeListener(_onHostChanged);
    super.dispose();
  }
}
