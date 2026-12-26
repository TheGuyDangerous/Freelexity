import 'package:freelexity/services/voice_assistant/settings/assistant_setup.dart';
import 'package:freelexity/services/voice_assistant/speaking/system_voices.dart';

class FakeAssistantSetup implements AssistantSetup {
  bool? isDefault = false;
  bool opens = true;
  int opened = 0;

  @override
  Future<bool?> isDefaultAssistant() async => isDefault;

  @override
  Future<bool> openSystemSettings() async {
    opened++;
    return opens;
  }
}

class FakeSystemVoices implements SystemVoices {
  final List<String> asked = [];

  @override
  Future<List<SystemVoice>> forLanguage(String languageCode) async {
    asked.add(languageCode);
    return [
      SystemVoice(name: '$languageCode-x-one', locale: languageCode),
      SystemVoice(name: '$languageCode-x-two', locale: languageCode),
    ];
  }
}
