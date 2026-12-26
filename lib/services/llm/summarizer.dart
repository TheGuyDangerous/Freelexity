import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/search_language.dart';
import 'claude/claude_provider.dart';
import 'groq/groq_provider.dart';
import 'llm_settings.dart';
import 'local_server/local_server_provider.dart';
import 'on_device/on_device_provider.dart';
import 'on_device/storage/model_fingerprint.dart';
import 'on_device/storage/model_store.dart';
import 'summarization_provider.dart';
import 'summary_cache.dart';

typedef ProviderFactory = Future<SummarizationProvider> Function(
  LlmSettings settings,
);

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
    ValueChanged<String>? onText,
    ValueChanged<String>? onModel,
  }) async {
    final provider = await _createProvider(await _settings.load());
    final model = provider.displayName;
    onModel?.call(model);
    final prefs = await SharedPreferences.getInstance();
    final useCache = !(prefs.getBool('incognitoMode') ?? false);
    final key = SummaryCache.keyFor(
      providerId: '${provider.id}|${SearchLanguage.code()}',
      query: query,
      content: content,
    );

    if (useCache) {
      final cached = await _cache.get(key);
      if (cached != null) return cached;
    }

    final summary = await provider.summarize(
      content: content,
      query: query,
      onText: onText,
    );
    final writer = provider.displayName;
    if (writer != model) {
      onModel?.call(writer);
    } else if (useCache) {
      await _cache.put(key, summary);
    }
    return summary;
  }

  static Future<SummarizationProvider> providerFor(
    LlmSettings settings, {
    ModelStore? store,
  }) async {
    switch (settings.provider) {
      case SummarizationProviderType.claude:
        return ClaudeProvider(model: settings.claudeModel);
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
          fingerprint: path == null ? null : await modelFingerprint(path),
        );
    }
  }
}
