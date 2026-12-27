import 'dart:isolate';

import '../../llm_settings.dart';
import '../catalog/curated_model.dart';
import '../storage/model_parts.dart';
import '../storage/model_store.dart';
import 'model_checksum.dart';

class ModelInstaller {
  final ModelStore store;
  final LlmSettingsStore _settings;
  final FileHasher _hasher;

  ModelInstaller({
    ModelStore? store,
    LlmSettingsStore? settings,
    this._hasher = sha256OfFile,
  }) : store = store ?? ModelStore(),
       _settings = settings ?? LlmSettingsStore();

  Future<void> install(CuratedModel model, ModelParts parts) async {
    await Isolate.run(parts.join);
    await checkModelFile(model, parts.joined, _hasher);
    await parts.joined.rename(parts.modelPath);

    final settings = await _settings.load();
    if (settings.onDeviceModelFile != null) return;
    await _settings.save(settings.copyWith(onDeviceModelFile: model.fileName));
  }
}
