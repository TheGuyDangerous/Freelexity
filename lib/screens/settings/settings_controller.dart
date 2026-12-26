import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/llm/llm_changes.dart';
import '../../utils/safe_change_notifier.dart';

class SettingsController extends SafeChangeNotifier {
  final TextEditingController groqApiKey = TextEditingController();
  bool enableImageSearch = true;
  bool writeAnswerLive = true;
  bool isIncognitoMode = false;
  bool useWhisperModel = false;
  bool _hasUnsavedChanges = false;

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
    groqApiKey.text = prefs.getString('groqApiKey') ?? '';
    isIncognitoMode = prefs.getBool('incognitoMode') ?? false;
    useWhisperModel = prefs.getBool('useWhisperModel') ?? false;
    enableImageSearch = prefs.getBool('enableImageSearch') ?? true;
    writeAnswerLive = prefs.getBool('writeAnswerLive') ?? true;
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('groqApiKey', groqApiKey.text);
    await prefs.setBool('incognitoMode', isIncognitoMode);
    await prefs.setBool('useWhisperModel', useWhisperModel);
    await prefs.setBool('enableImageSearch', enableImageSearch);
    await prefs.setBool('writeAnswerLive', writeAnswerLive);
    _hasUnsavedChanges = false;
    llmChanges.value++;
    notifyListeners();
  }

  void trimApiKeys() {
    final key = groqApiKey.text.trim();
    if (groqApiKey.text != key) groqApiKey.text = key;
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
    groqApiKey.dispose();
    super.dispose();
  }
}
