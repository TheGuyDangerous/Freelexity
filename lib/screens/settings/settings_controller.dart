import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/search_result.dart';
import '../../services/search_provider_preference.dart';

class SettingsController with ChangeNotifier {
  final TextEditingController braveApiKey = TextEditingController();
  final TextEditingController groqApiKey = TextEditingController();
  SearchProviderType searchProvider = SearchProviderType.brave;
  bool enableImageSearch = true;
  bool isIncognitoMode = false;
  bool useWhisperModel = false;
  bool detectAmbiguity = true;
  double ambiguityThreshold = 0.6;
  bool _hasUnsavedChanges = false;
  bool _isDisposed = false;

  bool get useGoogleSearch => searchProvider == SearchProviderType.google;
  bool get hasUnsavedChanges => _hasUnsavedChanges;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_isDisposed) return;
    braveApiKey.text = prefs.getString('braveApiKey') ?? '';
    groqApiKey.text = prefs.getString('groqApiKey') ?? '';
    isIncognitoMode = prefs.getBool('incognitoMode') ?? false;
    useWhisperModel = prefs.getBool('useWhisperModel') ?? false;
    searchProvider = SearchProviderPreference.read(prefs);
    detectAmbiguity = prefs.getBool('enableAmbiguityDetection') ?? true;
    enableImageSearch = prefs.getBool('enableImageSearch') ?? true;
    ambiguityThreshold = prefs.getDouble('ambiguityThreshold') ?? 0.6;
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('braveApiKey', braveApiKey.text);
    await prefs.setString('groqApiKey', groqApiKey.text);
    await prefs.setBool('incognitoMode', isIncognitoMode);
    await prefs.setBool('useWhisperModel', useWhisperModel);
    await SearchProviderPreference.write(prefs, searchProvider);
    await prefs.setBool('enableAmbiguityDetection', detectAmbiguity);
    await prefs.setBool('enableImageSearch', enableImageSearch);
    await prefs.setDouble('ambiguityThreshold', ambiguityThreshold);
    if (_isDisposed) return;
    _hasUnsavedChanges = false;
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
    _isDisposed = true;
    braveApiKey.dispose();
    groqApiKey.dispose();
    super.dispose();
  }
}
