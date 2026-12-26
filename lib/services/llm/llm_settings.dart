import 'package:shared_preferences/shared_preferences.dart';

import 'claude/claude_models.dart';
import 'llm_changes.dart';
import 'summarization_provider_type.dart';

export 'summarization_provider_type.dart';

class LlmSettings {
  const LlmSettings({
    this.provider = SummarizationProviderType.groq,
    this.claudeModel = defaultClaudeModel,
    this.serverEndpoint = '',
    this.serverModel = '',
    this.serverApiKey = '',
    this.onDeviceModelFile,
  });

  final SummarizationProviderType provider;

  final String claudeModel;

  final String serverEndpoint;
  final String serverModel;

  final String serverApiKey;

  final String? onDeviceModelFile;

  bool get requiresGroqKey => provider == SummarizationProviderType.groq;

  LlmSettings copyWith({
    SummarizationProviderType? provider,
    String? claudeModel,
    String? serverEndpoint,
    String? serverModel,
    String? serverApiKey,
    String? onDeviceModelFile,
    bool clearOnDeviceModel = false,
  }) {
    return LlmSettings(
      provider: provider ?? this.provider,
      claudeModel: claudeModel ?? this.claudeModel,
      serverEndpoint: serverEndpoint ?? this.serverEndpoint,
      serverModel: serverModel ?? this.serverModel,
      serverApiKey: serverApiKey ?? this.serverApiKey,
      onDeviceModelFile: clearOnDeviceModel
          ? null
          : (onDeviceModelFile ?? this.onDeviceModelFile),
    );
  }
}

class LlmSettingsStore {
  static const String providerKey = 'summarizationProvider';
  static const String claudeModelKey = 'claudeModel';
  static const String serverEndpointKey = 'localServerEndpoint';
  static const String serverModelKey = 'localServerModel';
  static const String serverApiKeyKey = 'localServerApiKey';
  static const String onDeviceModelKey = 'onDeviceModelFile';

  Future<LlmSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return LlmSettings(
      provider: SummarizationProviderType.fromStorage(
        prefs.getString(providerKey),
      ),
      claudeModel: prefs.getString(claudeModelKey) ?? defaultClaudeModel,
      serverEndpoint: prefs.getString(serverEndpointKey) ?? '',
      serverModel: prefs.getString(serverModelKey) ?? '',
      serverApiKey: prefs.getString(serverApiKeyKey) ?? '',
      onDeviceModelFile: prefs.getString(onDeviceModelKey),
    );
  }

  Future<void> save(LlmSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(providerKey, settings.provider.storageValue);
    await prefs.setString(claudeModelKey, settings.claudeModel);
    await prefs.setString(serverEndpointKey, settings.serverEndpoint);
    await prefs.setString(serverModelKey, settings.serverModel);
    await prefs.setString(serverApiKeyKey, settings.serverApiKey);
    final model = settings.onDeviceModelFile;
    if (model == null) {
      await prefs.remove(onDeviceModelKey);
    } else {
      await prefs.setString(onDeviceModelKey, model);
    }
    llmChanges.value++;
  }
}
