import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/search_result.dart';
import '../../services/llm/llm_changes.dart';
import '../../services/search/search_provider_preference.dart';
import '../../utils/safe_change_notifier.dart';

class SettingsController extends SafeChangeNotifier {
  final TextEditingController braveApiKey = TextEditingController();
  final TextEditingController groqApiKey = TextEditingController();
  SearchProviderType searchProvider = SearchProviderType.brave;
  bool enableImageSearch = true;
  bool isIncognitoMode = false;
  bool useWhisperModel = false;
  bool _hasUnsavedChanges = false;

  bool get useGoogleSearch => searchProvider == SearchProviderType.google;
  bool get hasUnsavedChanges => _hasUnsavedChanges;

  SettingsController() {
    llmChanges.addListener(_reload);
  }

  void _reload() {
    if (!_hasUnsavedChanges) load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (isDisposed) return;
    braveApiKey.text = prefs.getString('braveApiKey') ?? '';
    groqApiKey.text = prefs.getString('groqApiKey') ?? '';
    isIncognitoMode = prefs.getBool('incognitoMode') ?? false;
    useWhisperModel = prefs.getBool('useWhisperModel') ?? false;
    searchProvider = SearchProviderPreference.read(prefs);
    enableImageSearch = prefs.getBool('enableImageSearch') ?? true;
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('braveApiKey', braveApiKey.text);
    await prefs.setString('groqApiKey', groqApiKey.text);
    await prefs.setBool('incognitoMode', isIncognitoMode);
    await prefs.setBool('useWhisperModel', useWhisperModel);
    await SearchProviderPreference.write(prefs, searchProvider);
    await prefs.setBool('enableImageSearch', enableImageSearch);
    _hasUnsavedChanges = false;
    llmChanges.value++;
    notifyListeners();
  }

  void trimApiKeys() {
    for (final key in [braveApiKey, groqApiKey]) {
      if (key.text != key.text.trim()) key.text = key.text.trim();
    }
  }

  void change(VoidCallback update) {
    update();
    markChanged();
  }

  void markChanged() {
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  @override
  void dispose() {
    llmChanges.removeListener(_reload);
    braveApiKey.dispose();
    groqApiKey.dispose();
    super.dispose();
  }
}
