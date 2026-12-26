import 'package:shared_preferences/shared_preferences.dart';

/// Where search summaries come from.
enum SummarizationProviderType {
  groq('groq'),
  localServer('localServer'),
  onDevice('onDevice');

  const SummarizationProviderType(this.storageValue);

  /// The value kept in SharedPreferences.
  final String storageValue;

  static SummarizationProviderType fromStorage(String? value) =>
      values.firstWhere(
        (type) => type.storageValue == value,
        orElse: () => SummarizationProviderType.groq,
      );
}

/// The user's summarization choices.
class LlmSettings {
  const LlmSettings({
    this.provider = SummarizationProviderType.groq,
    this.serverEndpoint = '',
    this.serverModel = '',
    this.serverApiKey = '',
    this.onDeviceModelFile,
  });

  final SummarizationProviderType provider;

  /// Address of an OpenAI-compatible server, as typed.
  final String serverEndpoint;
  final String serverModel;

  /// Optional bearer token for servers that ask for one.
  final String serverApiKey;

  /// File name of the selected model in the model library, or null.
  final String? onDeviceModelFile;

  /// Only the Groq provider needs a Groq key to summarize.
  bool get requiresGroqKey => provider == SummarizationProviderType.groq;

  LlmSettings copyWith({
    SummarizationProviderType? provider,
    String? serverEndpoint,
    String? serverModel,
    String? serverApiKey,
    String? onDeviceModelFile,
    bool clearOnDeviceModel = false,
  }) {
    return LlmSettings(
      provider: provider ?? this.provider,
      serverEndpoint: serverEndpoint ?? this.serverEndpoint,
      serverModel: serverModel ?? this.serverModel,
      serverApiKey: serverApiKey ?? this.serverApiKey,
      onDeviceModelFile: clearOnDeviceModel
          ? null
          : (onDeviceModelFile ?? this.onDeviceModelFile),
    );
  }
}

/// Reads and writes [LlmSettings] in SharedPreferences, next to the app's
/// other settings.
class LlmSettingsStore {
  static const String providerKey = 'summarizationProvider';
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
      serverEndpoint: prefs.getString(serverEndpointKey) ?? '',
      serverModel: prefs.getString(serverModelKey) ?? '',
      serverApiKey: prefs.getString(serverApiKeyKey) ?? '',
      onDeviceModelFile: prefs.getString(onDeviceModelKey),
    );
  }

  Future<void> save(LlmSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(providerKey, settings.provider.storageValue);
    await prefs.setString(serverEndpointKey, settings.serverEndpoint);
    await prefs.setString(serverModelKey, settings.serverModel);
    await prefs.setString(serverApiKeyKey, settings.serverApiKey);
    final model = settings.onDeviceModelFile;
    if (model == null) {
      await prefs.remove(onDeviceModelKey);
    } else {
      await prefs.setString(onDeviceModelKey, model);
    }
  }
}
