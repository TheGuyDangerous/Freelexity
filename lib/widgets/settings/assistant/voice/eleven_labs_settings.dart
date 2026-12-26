import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/assistant/assistant_settings_controller.dart';
import '../../search/api_key_input.dart';
import 'eleven_labs_voice_picker.dart';

class ElevenLabsSettings extends StatelessWidget {
  final AssistantSettingsController controller;

  const ElevenLabsSettings({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final apiKey = controller.elevenLabs.apiKey;
    final error = controller.elevenLabs.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        ApiKeyInput(
          key: const Key('elevenlabs-key'),
          label: l10n.assistantSettingsElevenLabsKey,
          controller: apiKey,
          icon: Iconsax.key,
          onChanged: () => controller.change(
            (settings) =>
                settings.copyWith(elevenLabsApiKey: apiKey.text.trim()),
          ),
        ),
        ElevenLabsVoicePicker(controller: controller),
        if (error != null)
          Text(
            error,
            key: const Key('elevenlabs-error'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        const SizedBox(height: 4),
        Text(
          l10n.assistantSettingsElevenLabsHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
