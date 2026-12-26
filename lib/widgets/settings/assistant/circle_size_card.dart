import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/assistant/assistant_settings_controller.dart';
import '../../../services/voice_assistant/settings/assistant_settings.dart';
import 'assistant_choice_card.dart';
import 'circle_position_hint.dart';
import '../../../services/voice_assistant/settings/assistant_choices.dart';

class CircleSizeCard extends StatelessWidget {
  final AssistantSettingsController controller;

  const CircleSizeCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AssistantChoiceCard<AssistantCircleSize>(
      pickerKey: const Key('assistant-circle-size'),
      title: l10n.assistantSettingsCircleSize,
      icon: Iconsax.record_circle,
      selected: controller.settings.circleSize,
      options: {
        AssistantCircleSize.small: l10n.assistantSettingsCircleSmall,
        AssistantCircleSize.medium: l10n.assistantSettingsCircleMedium,
        AssistantCircleSize.large: l10n.assistantSettingsCircleLarge,
      },
      onSelected: (size) =>
          controller.change((settings) => settings.copyWith(circleSize: size)),
      footer: CirclePositionHint(
        isMoved: controller.settings.position != AssistantSettings.bottom,
        onReset: controller.resetPosition,
      ),
    );
  }
}
