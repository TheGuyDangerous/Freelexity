import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'llamadart_runtime.dart';
import 'local_llm_runtime.dart';
import 'model_speed_store.dart';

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
    ModelSpeedStore speeds = const ModelSpeedStore(),
  })  : _createRuntime = createRuntime ?? LlamadartRuntime.new,
        _speeds = speeds;

  /// 2048 tokens hold the prompt (about 1000 tokens of page text) and a
  /// 512-token summary while keeping the KV cache small on phones.
  static const int defaultContextSize = 2048;

  static final OnDeviceModelHost instance = OnDeviceModelHost();

  final LocalLlmRuntime Function() _createRuntime;
  final int contextSize;
  final ModelSpeedStore _speeds;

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

  /// How fast the last reply was written, in tokens per second, or null
  /// before the first reply or when the engine does not say.
  double? get lastTokensPerSecond => _lastTokensPerSecond;
  double? _lastTokensPerSecond;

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
        final stopwatch = Stopwatch()..start();
        final reply = await _runtime!.generate(
          system: system,
          user: user,
          maxTokens: maxTokens,
          temperature: temperature,
        );
        _recordSpeed(modelPath, reply, stopwatch.elapsed);
        return reply.text;
      } catch (e) {
        throw SummarizationException(L10n.current.onDeviceFailed(_describe(e)));
      } finally {
        _generating = false;
        notifyListeners();
      }
    });
  }

  /// Keeps the reply's speed for the model manager. Without the engine's
  /// own timing, the whole call (prompt included) is the measure.
  void _recordSpeed(String modelPath, LocalLlmReply reply, Duration elapsed) {
    final tokens = reply.completionTokens;
    final time = reply.generationTime ?? elapsed;
    if (tokens == null || tokens <= 0 || time <= Duration.zero) return;
    final speed =
        tokens / (time.inMicroseconds / Duration.microsecondsPerSecond);
    _lastTokensPerSecond = speed;
    unawaited(_speeds
        .record(p.basename(modelPath), speed)
        .catchError((Object e) => debugPrint('Could not save the speed: $e')));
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
