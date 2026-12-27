import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/search_language.dart';
import '../search/direct/simple_sum.dart';
import 'chat_prompt.dart';
import 'llm_settings.dart';
import 'on_device/on_device_model_host.dart';
import 'prompt/clean_reply.dart';
import 'prompt/cut_off_answer.dart';
import 'on_device/on_device_provider.dart';
import 'provider_for.dart';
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

  Future<void> warmUp({bool isNewQuestion = false}) async {
    if (isNewQuestion) OnDeviceModelHost.instance.stopWriting();
    try {
      final provider = await _createProvider(await _settings.load());
      if (provider is OnDeviceProvider) await provider.warmUp();
    } on Object catch (e) {
      debugPrint('Could not load the model early: $e');
    }
  }

  Future<String> chat(String text, {ValueChanged<String>? onModel}) async {
    final sum = solveSum(text);
    if (sum != null) return sum;
    final provider = await _createProvider(await _settings.load());
    onModel?.call(provider.displayName);
    final reply = await provider.complete(
      system: chatPrompt(),
      user: text,
      maxTokens: 100,
      temperature: 0.3,
    );
    return withoutCutOffMark(reply);
  }

  Future<String> summarize({
    required String content,
    required String query,
    String cutOffAnswer = '',
    bool isShort = false,
    ValueChanged<String>? onText,
    ValueChanged<String>? onModel,
  }) async {
    final provider = await _createProvider(await _settings.load());
    final model = provider.displayName;
    onModel?.call(model);
    final prefs = await SharedPreferences.getInstance();
    final useCache = !(prefs.getBool('incognitoMode') ?? false);
    final key = SummaryCache.keyFor(
      providerId: '${provider.id}|${SearchLanguage.code()}|$isShort',
      query: query,
      content: content,
    );

    if (useCache && cutOffAnswer.isEmpty) {
      final cached = await _cache.get(key);
      if (cached != null) return cached;
    }

    final written = withoutCutOffMark(cutOffAnswer);
    final rest = await provider.summarize(
      content: content,
      query: query,
      written: written,
      isShort: isShort,
      onText: onText == null
          ? null
          : (text) => onText(joinAnswer(written, cleanReply(text))),
    );
    final summary = joinAnswer(written, rest);
    final writer = provider.displayName;
    if (writer != model) {
      onModel?.call(writer);
    } else if (useCache) {
      await _cache.put(key, summary);
    }
    return summary;
  }
}
