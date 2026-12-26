import '../../l10n/l10n.dart';
import '../../services/search/search_service.dart';
import 'settings_controller.dart';

class ApiKeyCheck {
  final SearchService _searchService;

  ApiKeyCheck({SearchService? searchService})
    : _searchService = searchService ?? SearchService();

  Future<String?> findProblem(
    SettingsController settings,
    AppLocalizations l10n,
  ) async {
    final key = settings.braveApiKey.text;
    if (settings.useGoogleSearch || key.isEmpty) return null;
    final works = await _searchService.validateBraveApiKey(key);
    return works ? null : l10n.settingsApiKeysInvalid;
  }
}
