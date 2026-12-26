import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'local_llm_runtime.dart';

enum ModelLoadState { unloaded, loading, loaded, failed }

class ModelLoader {
  final LocalLlmRuntime Function() createRuntime;
  final int contextSize;
  final VoidCallback onChanged;

  LocalLlmRuntime? _runtime;
  ModelLoadState _state = ModelLoadState.unloaded;
  String? _modelPath;
  String? _error;

  ModelLoader({
    required this.createRuntime,
    required this.contextSize,
    required this.onChanged,
  });

  ModelLoadState get state => _state;

  String? get modelPath => _modelPath;

  String? get error => _error;

  bool isLoaded(String modelPath) =>
      _state == ModelLoadState.loaded && _modelPath == modelPath;

  Future<LocalLlmRuntime> load(String modelPath) async {
    final current = _runtime;
    if (current != null && isLoaded(modelPath)) return current;

    _update(ModelLoadState.loading, modelPath);
    try {
      final runtime = _runtime ??= createRuntime();
      await runtime.unload();
      await runtime.load(modelPath, contextSize: contextSize);
      _update(ModelLoadState.loaded, modelPath);
      return runtime;
    } catch (e) {
      final reason = describeRuntimeError(e);
      _update(ModelLoadState.failed, modelPath, reason);
      throw SummarizationException(
        L10n.current.modelLoadFailed(p.basename(modelPath), reason),
      );
    }
  }

  Future<void> unload() async {
    await _runtime?.unload();
    _update(ModelLoadState.unloaded, null);
  }

  void _update(ModelLoadState state, String? modelPath, [String? error]) {
    _state = state;
    _modelPath = modelPath;
    _error = error;
    onChanged();
  }
}

String describeRuntimeError(Object error) {
  final text = error is StateError ? error.message : error.toString();
  return text.replaceFirst(RegExp(r'^\w*Exception: '), '');
}
