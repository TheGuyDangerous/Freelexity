import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/assistant/assistant_settings_controller.dart';
import '../../common/settings_card.dart';
import 'eleven_labs_settings.dart';
import 'voice_engine_picker.dart';
import '../../../../services/voice_assistant/settings/assistant_choices.dart';

class VoiceEngineCard extends StatelessWidget {
  final AssistantSettingsController controller;

  const VoiceEngineCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final engine = controller.settings.voiceEngine;

    return SettingsCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.assistantSettingsVoiceEngine,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            VoiceEnginePicker(
              selected: engine,
              onSelected: (engine) => controller.change(
                (settings) => settings.copyWith(voiceEngine: engine),
              ),
            ),
            if (engine == AssistantVoiceEngine.elevenLabs)
              ElevenLabsSettings(controller: controller),
          ],
        ),
      ),
    );
  }
}
