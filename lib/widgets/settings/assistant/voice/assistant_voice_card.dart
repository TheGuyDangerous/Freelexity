import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/assistant/assistant_settings_controller.dart';
import '../../common/settings_card.dart';
import 'phone_voice_picker.dart';
import 'speech_rate_slider.dart';

class AssistantVoiceCard extends StatelessWidget {
  final AssistantSettingsController controller;

  const AssistantVoiceCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsCard(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Iconsax.voice_square),
              title: Text(l10n.assistantSettingsVoice),
              subtitle: Text(l10n.assistantSettingsVoiceDescription),
            ),
            PhoneVoicePicker(controller: controller),
            const SizedBox(height: 12),
            SpeechRateSlider(controller: controller),
          ],
        ),
      ),
    );
  }
}
