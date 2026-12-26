import 'package:material_ui/material_ui.dart';

import '../../../services/voice_assistant/settings/assistant_settings_store.dart';
import '../../../services/voice_assistant/settings/assistant_setup.dart';
import '../../../services/voice_assistant/speaking/eleven_labs_api.dart';
import '../../../services/voice_assistant/speaking/system_voices.dart';
import 'assistant_settings_screen_state.dart';

class AssistantSettingsScreen extends StatefulWidget {
  final AssistantSettingsStore store;
  final AssistantSetup? setup;
  final SystemVoices? voices;
  final ElevenLabsApi Function(String apiKey) elevenLabs;

  const AssistantSettingsScreen({
    super.key,
    this.store = const AssistantSettingsStore(),
    this.setup,
    this.voices,
    this.elevenLabs = _elevenLabsFor,
  });

  static ElevenLabsApi _elevenLabsFor(String apiKey) =>
      ElevenLabsApi(apiKey: apiKey);

  @override
  State<AssistantSettingsScreen> createState() =>
      AssistantSettingsScreenState();
}
