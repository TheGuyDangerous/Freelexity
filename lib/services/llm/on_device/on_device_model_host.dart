import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'llamadart_runtime.dart';
import 'local_llm_runtime.dart';

enum ModelLoadState { unloaded, loading, loaded, failed }

/// Owns the one on-device model the app keeps in memory.
///
/// Searches and the model manager share [instance], so a model loaded from
/// the settings stays loaded for the next search and is unloaded in one
/// place. Loads, unloads and generations run one at a time, in call order.
class OnDeviceModelHost extends ChangeNotifier {
  OnDeviceModelHost({
    LocalLlmRuntime Function()? createRuntime,
    this.contextSize = defaultContextSize,
  }) : _createRuntime = createRuntime ?? LlamadartRuntime.new;

  /// 2048 tokens hold the prompt (about 1000 tokens of page text) and a
  /// 512-token summary while keeping the KV cache small on phones.
  static const int defaultContextSize = 2048;

  static final OnDeviceModelHost instance = OnDeviceModelHost();

  final LocalLlmRuntime Function() _createRuntime;
  final int contextSize;

  LocalLlmRuntime? _runtime;
  Future<void> _queue = Future<void>.value();

  ModelLoadState _state = ModelLoadState.unloaded;
  String? _modelPath;
  String? _error;
  bool _generating = false;

  ModelLoadState get state => _state;

  /// The model that is loaded, loading, or failed to load.
  String? get modelPath => _modelPath;

  /// Why the last load failed, when [state] is [ModelLoadState.failed].
  String? get error => _error;

  bool get isGenerating => _generating;

  bool isLoaded(String modelPath) =>
      _state == ModelLoadState.loaded && _modelPath == modelPath;

  /// Loads [modelPath], replacing the loaded model. Throws a
  /// [SummarizationException] when the model cannot be loaded.
  Future<void> load(String modelPath) => _serialized(() => _load(modelPath));

  /// Frees the loaded model's memory.
  Future<void> unload() => _serialized(_unload);

  /// Generates a reply with [modelPath], loading it first if needed.
  Future<String> generate({
    required String modelPath,
    required String system,
    required String user,
    required int maxTokens,
    double temperature = 0.2,
  }) {
    return _serialized(() async {
      await _load(modelPath);
      _generating = true;
      notifyListeners();
      try {
        return await _runtime!.generate(
          system: system,
          user: user,
          maxTokens: maxTokens,
          temperature: temperature,
        );
      } catch (e) {
        throw SummarizationException(L10n.current.onDeviceFailed(_describe(e)));
      } finally {
        _generating = false;
        notifyListeners();
      }
    });
  }

  Future<void> _load(String modelPath) async {
    if (isLoaded(modelPath)) return;

    _state = ModelLoadState.loading;
    _modelPath = modelPath;
    _error = null;
    notifyListeners();
    try {
      final runtime = _runtime ??= _createRuntime();
      await runtime.unload();
      await runtime.load(modelPath, contextSize: contextSize);
      _state = ModelLoadState.loaded;
    } catch (e) {
      _state = ModelLoadState.failed;
      _error = _describe(e);
      throw SummarizationException(
          L10n.current.modelLoadFailed(p.basename(modelPath), '$_error'));
    } finally {
      notifyListeners();
    }
  }

  Future<void> _unload() async {
    await _runtime?.unload();
    _state = ModelLoadState.unloaded;
    _modelPath = null;
    _error = null;
    notifyListeners();
  }

  Future<T> _serialized<T>(Future<T> Function() operation) {
    final result = _queue.then((_) => operation());
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  static String _describe(Object error) {
    final text = error is StateError ? error.message : error.toString();
    return text.replaceFirst(RegExp(r'^\w*Exception: '), '');
  }
}
