import '../../l10n/l10n.dart';
import '../../services/llm/groq/groq_api_service.dart';
import '../../services/llm/llm_settings.dart';
import '../../services/search/search_service.dart';
import 'settings_controller.dart';

class ApiKeyCheck {
  final SearchService _searchService;
  final GroqApiService _groqApiService;

  ApiKeyCheck({SearchService? searchService, GroqApiService? groqApiService})
    : _searchService = searchService ?? SearchService(),
      _groqApiService = groqApiService ?? GroqApiService();

  Future<String?> findProblem(
    SettingsController settings,
    AppLocalizations l10n,
  ) async {
    final braveWorks = await _braveKeyWorks(settings);
    final groqWorks = await _groqKeyWorks(settings);
    if (settings.useGoogleSearch) {
      return groqWorks ? null : l10n.settingsGroqKeyInvalid;
    }
    return braveWorks && groqWorks ? null : l10n.settingsApiKeysInvalid;
  }

  Future<bool> _braveKeyWorks(SettingsController settings) async {
    final key = settings.braveApiKey.text;
    if (settings.useGoogleSearch || key.isEmpty) return true;
    return _searchService.validateBraveApiKey(key);
  }

  Future<bool> _groqKeyWorks(SettingsController settings) async {
    final key = settings.groqApiKey.text;
    if (key.isNotEmpty) return _groqApiService.validateApiKey(key);
    final llmSettings = await LlmSettingsStore().load();
    return !llmSettings.requiresGroqKey;
  }
}
