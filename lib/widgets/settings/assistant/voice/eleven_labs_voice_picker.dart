import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/assistant/assistant_settings_controller.dart';
import '../../../../services/voice_assistant/speaking/eleven_labs_voice.dart';
import '../../../common/glass/glass_button.dart';

class ElevenLabsVoicePicker extends StatelessWidget {
  final AssistantSettingsController controller;

  const ElevenLabsVoicePicker({super.key, required this.controller});

  List<ElevenLabsVoice> _voices() {
    final voices = controller.elevenLabs.voices;
    final pickedId = controller.settings.elevenLabsVoiceId;
    if (pickedId == null || voices.any((voice) => voice.id == pickedId)) {
      return voices;
    }
    final name = controller.settings.elevenLabsVoiceName ?? pickedId;
    return [...voices, ElevenLabsVoice(id: pickedId, name: name)];
  }

  void _pick(ElevenLabsVoice voice) {
    controller.change(
      (settings) => settings.copyWith(
        elevenLabsVoiceId: voice.id,
        elevenLabsVoiceName: voice.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final elevenLabs = controller.elevenLabs;
    final voices = _voices();

    return Row(
      children: [
        Expanded(
          child: DropdownButton<String>(
            key: const Key('elevenlabs-voice'),
            isExpanded: true,
            value: controller.settings.elevenLabsVoiceId,
            hint: Text(l10n.assistantSettingsElevenLabsPick),
            items: [
              for (final voice in voices)
                DropdownMenuItem(
                  value: voice.id,
                  child: Text(voice.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (id) =>
                _pick(voices.firstWhere((voice) => voice.id == id)),
          ),
        ),
        const SizedBox(width: 8),
        GlassButton(
          text: l10n.assistantSettingsElevenLabsLoad,
          isBusy: elevenLabs.isLoading,
          onPressed: elevenLabs.isLoading ? null : elevenLabs.load,
          fallback: TextButton(
            key: const Key('elevenlabs-load'),
            onPressed: elevenLabs.isLoading ? null : elevenLabs.load,
            child: Text(l10n.assistantSettingsElevenLabsLoad),
          ),
        ),
      ],
    );
  }
}
