import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../utils/one_at_a_time.dart';
import 'llamadart_runtime.dart';
import 'local_llm_runtime.dart';
import 'model_loader.dart';
import 'model_writer.dart';
import 'speed/model_speed_recorder.dart';
import 'speed/model_speed_store.dart';

class OnDeviceModelHost extends ChangeNotifier {
  static const int defaultContextSize = 4096;

  static final OnDeviceModelHost instance = OnDeviceModelHost();

  final LocalLlmRuntime Function() _createRuntime;
  final int contextSize;
  final ModelSpeedRecorder _speed;

  late final ModelLoader _loader = ModelLoader(
    createRuntime: _createRuntime,
    contextSize: contextSize,
    onChanged: notifyListeners,
  );
  late final ModelWriter _writer = ModelWriter(_speed, notifyListeners);
  final OneAtATime _queue = OneAtATime();
  String? _lastSystem;

  OnDeviceModelHost({
    this._createRuntime = LlamadartRuntime.new,
    this.contextSize = defaultContextSize,
    ModelSpeedStore speeds = const ModelSpeedStore(),
  }) : _speed = ModelSpeedRecorder(speeds);

  ModelLoadState get state => _loader.state;

  String? get modelPath => _loader.modelPath;

  String? get error => _loader.error;

  bool get isGenerating => _writer.isWriting;

  double? get lastTokensPerSecond => _speed.lastTokensPerSecond;

  bool isLoaded(String modelPath) => _loader.isLoaded(modelPath);

  Future<void> load(String modelPath) =>
      _queue.run(() => _loader.load(modelPath));

  Future<void> unload() => _queue.run(_loader.unload);

  void stopWriting() => _writer.stop();

  Future<void> warmUp(String modelPath, {required String system}) {
    return _queue.run(() async {
      if (_loader.isLoaded(modelPath) && _lastSystem == system) return;
      final runtime = await _loader.load(modelPath);
      _lastSystem = system;
      await runtime.generate(
        system: system,
        user: '',
        maxTokens: 1,
        temperature: 0,
      );
    });
  }

  Future<String> generate({
    required String modelPath,
    required String system,
    required String user,
    required int maxTokens,
    double temperature = 0.2,
    String? grammar,
    ValueChanged<String>? onText,
  }) {
    final turn = _writer.turn;
    return _queue.run(() async {
      _writer.checkTurn(turn);
      final runtime = await _loader.load(modelPath);
      _lastSystem = system;
      return _writer.write(
        runtime,
        turn,
        modelPath,
        () => runtime.generate(
          system: system,
          user: user,
          maxTokens: maxTokens,
          temperature: temperature,
          grammar: grammar,
          onText: onText,
        ),
      );
    });
  }
}
