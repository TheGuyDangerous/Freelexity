import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/search_language.dart';
import 'groq_provider.dart';
import 'llm_settings.dart';
import 'local_server_provider.dart';
import 'on_device/model_store.dart';
import 'on_device/on_device_provider.dart';
import 'summarization_provider.dart';
import 'summary_cache.dart';

/// Builds the provider the settings ask for.
typedef ProviderFactory = Future<SummarizationProvider> Function(
  LlmSettings settings,
);

/// What SearchService calls to summarize: picks the provider from the
/// user's settings and serves repeated summaries from the [SummaryCache].
///
/// With a local server or on-device provider no Groq key is needed, and
/// with the on-device provider nothing leaves the phone. In incognito mode
/// summaries are neither read from nor written to the cache.
class Summarizer {
  Summarizer({
    LlmSettingsStore? settings,
    SummaryCache? cache,
    ProviderFactory? createProvider,
  }) : _settings = settings ?? LlmSettingsStore(),
       _cache = cache ?? SummaryCache(),
       _createProvider = createProvider ?? providerFor;

  final LlmSettingsStore _settings;
  final SummaryCache _cache;
  final ProviderFactory _createProvider;

  Future<String> summarize({
    required String content,
    required String query,
  }) async {
    final provider = await _createProvider(await _settings.load());
    final prefs = await SharedPreferences.getInstance();
    final useCache = !(prefs.getBool('incognitoMode') ?? false);
    // Summaries are written in the app's language, so they are cached per
    // language.
    final key = SummaryCache.keyFor(
      providerId: '${provider.id}|${SearchLanguage.code()}',
      query: query,
      content: content,
    );

    if (useCache) {
      final cached = await _cache.get(key);
      if (cached != null) return cached;
    }

    final summary = await provider.summarize(content: content, query: query);
    if (useCache) await _cache.put(key, summary);
    return summary;
  }

  /// The provider for [settings], resolving the on-device model file in
  /// [store].
  static Future<SummarizationProvider> providerFor(
    LlmSettings settings, {
    ModelStore? store,
  }) async {
    switch (settings.provider) {
      case SummarizationProviderType.groq:
        return GroqProvider();
      case SummarizationProviderType.localServer:
        return LocalServerProvider(
          endpoint: settings.serverEndpoint,
          model: settings.serverModel,
          apiKey: settings.serverApiKey,
        );
      case SummarizationProviderType.onDevice:
        final file = settings.onDeviceModelFile;
        final path = file == null
            ? null
            : await (store ?? ModelStore()).pathFor(file);
        return OnDeviceProvider(
          modelPath: path,
          fingerprint: path == null
              ? null
              : await OnDeviceProvider.fingerprintOf(path),
        );
    }
  }
}
