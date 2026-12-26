import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'answer_models.dart';
import 'claude/claude_key_store.dart';
import 'llm_settings.dart';

Future<void> cleanUpOldSettings({AnswerModels? answerModels}) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('groqApiKey');
  await prefs.remove('useWhisperModel');
  if (prefs.getString(LlmSettingsStore.providerKey) == 'groq') {
    await prefs.remove(LlmSettingsStore.providerKey);
  }
  if (!prefs.containsKey(LlmSettingsStore.providerKey)) {
    try {
      await _chooseModel(answerModels ?? AnswerModels());
    } on Exception catch (e) {
      debugPrint('Could not choose a model: $e');
    }
  }
}

Future<void> _chooseModel(AnswerModels answerModels) async {
  if (await answerModels.selected() != null) return;
  final onPhone = await answerModels.usable(SummarizationProviderType.onDevice);
  if (onPhone.isNotEmpty) return answerModels.choose(onPhone.first);
  if ((await const ClaudeKeyStore().read()).isEmpty) return;
  final store = LlmSettingsStore();
  final settings = await store.load();
  await store.save(
    settings.copyWith(provider: SummarizationProviderType.claude),
  );
}
