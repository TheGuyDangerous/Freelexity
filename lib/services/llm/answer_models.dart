import 'package:shared_preferences/shared_preferences.dart';

import '../../models/answer_model.dart';
import 'claude/claude_key_store.dart';
import 'claude/claude_models.dart';
import 'groq/groq_api_service.dart';
import 'llm_settings.dart';
import 'on_device/on_device_support.dart';
import 'on_device/storage/model_store.dart';

class AnswerModels {
  final LlmSettingsStore _settings = LlmSettingsStore();
  final ModelStore _modelStore;

  AnswerModels({ModelStore? modelStore})
    : _modelStore = modelStore ?? ModelStore();

  Future<AnswerModel?> selected() async {
    final settings = await _settings.load();
    final id = _selectedId(settings);
    final models = await usable(settings.provider);
    return models.where((model) => model.id == id).firstOrNull;
  }

  Future<void> choose(AnswerModel model) async {
    final settings = await _settings.load();
    await _settings.save(switch (model.provider) {
      SummarizationProviderType.claude => settings.copyWith(
        provider: model.provider,
        claudeModel: model.id,
      ),
      SummarizationProviderType.onDevice => settings.copyWith(
        provider: model.provider,
        onDeviceModelFile: model.id,
      ),
      _ => settings.copyWith(provider: model.provider),
    });
  }

  Future<List<AnswerModel>> usable(SummarizationProviderType provider) async {
    return [
      for (final (id, name) in await _namesOf(provider))
        AnswerModel(provider: provider, id: id, name: name),
    ];
  }

  Future<List<(String, String)>> _namesOf(
    SummarizationProviderType provider,
  ) async {
    switch (provider) {
      case SummarizationProviderType.claude:
        if ((await const ClaudeKeyStore().read()).isEmpty) return const [];
        final models = await const ClaudeModels().load();
        return [for (final id in models) (id, claudeModelName(id))];
      case SummarizationProviderType.groq:
        final prefs = await SharedPreferences.getInstance();
        if ((prefs.getString('groqApiKey') ?? '').isEmpty) return const [];
        return const [(GroqApiService.model, GroqApiService.modelName)];
      case SummarizationProviderType.localServer:
        final settings = await _settings.load();
        final model = settings.serverModel;
        if (settings.serverEndpoint.isEmpty || model.isEmpty) return const [];
        return [(model, model)];
      case SummarizationProviderType.onDevice:
        if (!onDeviceInferenceSupported()) return const [];
        final models = await _modelStore.list();
        return [for (final m in models) (m.fileName, m.displayName)];
    }
  }

  String? _selectedId(LlmSettings settings) => switch (settings.provider) {
    SummarizationProviderType.claude => settings.claudeModel,
    SummarizationProviderType.groq => GroqApiService.model,
    SummarizationProviderType.localServer => settings.serverModel,
    SummarizationProviderType.onDevice => settings.onDeviceModelFile,
  };
}
