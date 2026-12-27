import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/assistant/assistant_settings_controller.dart';
import '../../../../services/voice_assistant/settings/assistant_settings.dart';
import '../../../../utils/liquid_glass.dart';
import '../../../common/glass/glass_slider.dart';

class SpeechRateSlider extends StatelessWidget {
  final AssistantSettingsController controller;

  const SpeechRateSlider({super.key, required this.controller});

  void _save(double rate) =>
      controller.change((settings) => settings.copyWith(speechRate: rate));

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.assistantSettingsSpeechRate, style: textTheme.titleSmall),
        Row(
          spacing: LiquidGlass.isAvailable ? 10 : 0,
          children: [
            Text(
              l10n.assistantSettingsSpeechRateSlower,
              style: textTheme.bodySmall,
            ),
            Expanded(
              child: GlassSlider(
                value: controller.settings.speechRate,
                min: AssistantSettings.minSpeechRate,
                max: AssistantSettings.maxSpeechRate,
                divisions: 15,
                label: l10n.assistantSettingsSpeechRate,
                onChanged: controller.previewSpeechRate,
                onChangeEnd: _save,
                fallback: Slider(
                  key: const Key('assistant-speech-rate'),
                  value: controller.settings.speechRate,
                  min: AssistantSettings.minSpeechRate,
                  max: AssistantSettings.maxSpeechRate,
                  divisions: 15,
                  onChanged: controller.previewSpeechRate,
                  onChangeEnd: _save,
                ),
              ),
            ),
            Text(
              l10n.assistantSettingsSpeechRateFaster,
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}
