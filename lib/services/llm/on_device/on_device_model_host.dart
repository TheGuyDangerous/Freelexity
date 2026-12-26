import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'llamadart_runtime.dart';
import 'local_llm_runtime.dart';
import 'model_speed_store.dart';

enum ModelLoadState { unloaded, loading, loaded, failed }

class OnDeviceModelHost extends ChangeNotifier {
  OnDeviceModelHost({
    LocalLlmRuntime Function()? createRuntime,
    this.contextSize = defaultContextSize,
    this._speeds = const ModelSpeedStore(),
  }) : _createRuntime = createRuntime ?? LlamadartRuntime.new;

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

  String? get modelPath => _modelPath;

  String? get error => _error;

  bool get isGenerating => _generating;

  double? get lastTokensPerSecond => _lastTokensPerSecond;
  double? _lastTokensPerSecond;

  bool isLoaded(String modelPath) =>
      _state == ModelLoadState.loaded && _modelPath == modelPath;

  Future<void> load(String modelPath) => _serialized(() => _load(modelPath));

  Future<void> unload() => _serialized(_unload);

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

  void _recordSpeed(String modelPath, LocalLlmReply reply, Duration elapsed) {
    final tokens = reply.completionTokens;
    final time = reply.generationTime ?? elapsed;
    if (tokens == null || tokens <= 0 || time <= Duration.zero) return;
    final speed =
        tokens / (time.inMicroseconds / Duration.microsecondsPerSecond);
    _lastTokensPerSecond = speed;
    unawaited(
      _speeds
          .record(p.basename(modelPath), speed)
          .catchError((Object e) => debugPrint('Could not save the speed: $e')),
    );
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
        L10n.current.modelLoadFailed(p.basename(modelPath), '$_error'),
      );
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
