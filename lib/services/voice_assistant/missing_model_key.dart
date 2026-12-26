import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';
import '../../utils/constants.dart';
import '../llm/claude/claude_key_store.dart';
import '../llm/llm_settings.dart';

Future<String?> missingModelKey(LlmSettings settings) async {
  switch (settings.provider) {
    case SummarizationProviderType.claude:
      final key = await const ClaudeKeyStore().read();
      if (key.isNotEmpty) return null;
      return L10n.current.assistantNeedsClaudeKey(AppConstants.appName);
    case SummarizationProviderType.groq:
      final prefs = await SharedPreferences.getInstance();
      if ((prefs.getString('groqApiKey') ?? '').isNotEmpty) return null;
      return L10n.current.assistantNeedsGroqKey(AppConstants.appName);
    case SummarizationProviderType.localServer:
    case SummarizationProviderType.onDevice:
      return null;
  }
}
