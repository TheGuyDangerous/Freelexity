import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/llm/llm_changes.dart';
import '../../utils/safe_change_notifier.dart';

class SettingsController extends SafeChangeNotifier {
  bool enableImageSearch = true;
  bool writeAnswerLive = true;
  bool isIncognitoMode = false;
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
    isIncognitoMode = prefs.getBool('incognitoMode') ?? false;
    enableImageSearch = prefs.getBool('enableImageSearch') ?? true;
    writeAnswerLive = prefs.getBool('writeAnswerLive') ?? true;
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('incognitoMode', isIncognitoMode);
    await prefs.setBool('enableImageSearch', enableImageSearch);
    await prefs.setBool('writeAnswerLive', writeAnswerLive);
    _hasUnsavedChanges = false;
    llmChanges.value++;
    notifyListeners();
  }

  void change(VoidCallback update) {
    update();
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  @override
  void dispose() {
    llmChanges.removeListener(_reload);
    super.dispose();
  }
}
