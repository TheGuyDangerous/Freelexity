import '../../l10n/l10n.dart';
import '../../services/llm/groq/groq_api_service.dart';
import '../../services/llm/llm_settings.dart';
import 'settings_controller.dart';

class ApiKeyCheck {
  final GroqApiService _groqApiService;

  ApiKeyCheck({GroqApiService? groqApiService})
    : _groqApiService = groqApiService ?? GroqApiService();

  Future<String?> findProblem(
    SettingsController settings,
    AppLocalizations l10n,
  ) async {
    final key = settings.groqApiKey.text;
    if (key.isEmpty) {
      final llmSettings = await LlmSettingsStore().load();
      return llmSettings.requiresGroqKey ? l10n.settingsGroqKeyInvalid : null;
    }
    final works = await _groqApiService.validateApiKey(key);
    return works ? null : l10n.settingsGroqKeyInvalid;
  }
}
