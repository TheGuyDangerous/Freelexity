import 'package:material_ui/material_ui.dart';

import '../../services/voice_assistant/assistant_settings.dart';
import '../../services/voice_assistant/assistant_setup.dart';
import '../../services/voice_assistant/elevenlabs_speech_output.dart';
import '../../services/voice_assistant/system_voices.dart';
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
