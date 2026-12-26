import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/assistant/assistant_settings_controller.dart';
import 'assistant_choice_card.dart';
import '../../../services/voice_assistant/settings/assistant_choices.dart';

class AssistantAnimationCard extends StatelessWidget {
  final AssistantSettingsController controller;

  const AssistantAnimationCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AssistantChoiceCard<AssistantAnimation>(
      pickerKey: const Key('assistant-animation'),
      title: l10n.assistantSettingsAnimation,
      icon: Iconsax.magic_star,
      selected: controller.settings.animation,
      options: {
        AssistantAnimation.off: l10n.assistantSettingsAnimationOff,
        AssistantAnimation.calm: l10n.assistantSettingsAnimationCalm,
        AssistantAnimation.normal: l10n.assistantSettingsAnimationNormal,
        AssistantAnimation.lively: l10n.assistantSettingsAnimationLively,
      },
      onSelected: (animation) => controller.change(
        (settings) => settings.copyWith(animation: animation),
      ),
    );
  }
}
