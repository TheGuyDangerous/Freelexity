import 'dart:async';

import '../../../services/voice_assistant/settings/assistant_settings.dart';
import '../../../services/voice_assistant/settings/assistant_settings_store.dart';
import '../../../services/voice_assistant/settings/assistant_setup.dart';
import '../../../services/voice_assistant/speaking/system_voices.dart';
import '../../../utils/safe_change_notifier.dart';
import 'eleven_labs_voices_controller.dart';

class AssistantSettingsController extends SafeChangeNotifier {
  final AssistantSettingsStore store;
  final AssistantSetup setup;
  final SystemVoices phoneVoices;
  final ElevenLabsVoicesController elevenLabs;

  AssistantSettings _settings = const AssistantSettings();
  bool _isLoaded = false;
  bool? _isDefaultAssistant;
  List<SystemVoice> _voices = const [];
  String? _voicesLanguage;

  AssistantSettingsController({
    required this.store,
    required this.setup,
    required this.phoneVoices,
    required this.elevenLabs,
  }) {
    elevenLabs.addListener(notifyListeners);
  }

  AssistantSettings get settings => _settings;
  bool get isLoaded => _isLoaded;
  bool? get isDefaultAssistant => _isDefaultAssistant;
  List<SystemVoice> get voices => _voices;

  Future<void> load() async {
    final settings = await store.load();
    if (isDisposed) return;
    elevenLabs.apiKey.text = settings.elevenLabsApiKey;
    _settings = settings;
    _isLoaded = true;
    notifyListeners();
    await loadDefaultAssistant();
  }

  Future<void> loadDefaultAssistant() async {
    _isDefaultAssistant = await setup.isDefaultAssistant();
    notifyListeners();
  }

  Future<void> loadVoices(String language) async {
    if (language == _voicesLanguage) return;
    _voicesLanguage = language;
    final voices = await phoneVoices.forLanguage(language);
    if (language != _voicesLanguage) return;
    _voices = voices;
    notifyListeners();
  }

  void change(AssistantSettings Function(AssistantSettings settings) update) {
    _settings = update(_settings);
    notifyListeners();
    unawaited(store.save(_settings));
  }

  void previewSpeechRate(double rate) {
    _settings = _settings.copyWith(speechRate: rate);
    notifyListeners();
  }

  void resetPosition() {
    _settings = _settings.copyWith(position: AssistantSettings.bottom);
    notifyListeners();
    unawaited(store.savePosition(AssistantSettings.bottom));
  }

  @override
  void dispose() {
    elevenLabs.dispose();
    super.dispose();
  }
}
