import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'llamadart_runtime.dart';
import 'local_llm_runtime.dart';
import 'model_loader.dart';
import 'model_speed_recorder.dart';
import 'model_speed_store.dart';

export 'model_loader.dart' show ModelLoadState;

class OnDeviceModelHost extends ChangeNotifier {
  static const int defaultContextSize = 2048;

  static final OnDeviceModelHost instance = OnDeviceModelHost();

  final LocalLlmRuntime Function() _createRuntime;
  final int contextSize;
  final ModelSpeedRecorder _speed;

  late final ModelLoader _loader = ModelLoader(
    createRuntime: _createRuntime,
    contextSize: contextSize,
    onChanged: notifyListeners,
  );
  Future<void> _queue = Future<void>.value();
  bool _generating = false;

  OnDeviceModelHost({
    this._createRuntime = LlamadartRuntime.new,
    this.contextSize = defaultContextSize,
    ModelSpeedStore speeds = const ModelSpeedStore(),
  }) : _speed = ModelSpeedRecorder(speeds);

  ModelLoadState get state => _loader.state;

  String? get modelPath => _loader.modelPath;

  String? get error => _loader.error;

  bool get isGenerating => _generating;

  double? get lastTokensPerSecond => _speed.lastTokensPerSecond;

  bool isLoaded(String modelPath) => _loader.isLoaded(modelPath);

  Future<void> load(String modelPath) =>
      _oneAtATime(() => _loader.load(modelPath));

  Future<void> unload() => _oneAtATime(_loader.unload);

  Future<String> generate({
    required String modelPath,
    required String system,
    required String user,
    required int maxTokens,
    double temperature = 0.2,
  }) {
    return _oneAtATime(() async {
      final runtime = await _loader.load(modelPath);
      _setGenerating(true);
      try {
        final stopwatch = Stopwatch()..start();
        final reply = await runtime.generate(
          system: system,
          user: user,
          maxTokens: maxTokens,
          temperature: temperature,
        );
        unawaited(_speed.record(modelPath, reply, stopwatch.elapsed));
        return reply.text;
      } catch (e) {
        final reason = describeRuntimeError(e);
        throw SummarizationException(L10n.current.onDeviceFailed(reason));
      } finally {
        _setGenerating(false);
      }
    });
  }

  void _setGenerating(bool generating) {
    _generating = generating;
    notifyListeners();
  }

  Future<T> _oneAtATime<T>(Future<T> Function() operation) {
    final result = _queue.then((_) => operation());
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
