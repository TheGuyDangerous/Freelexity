import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/assistant/assistant_settings_controller.dart';
import '../common/settings_card.dart';

class AssistantHapticsCard extends StatelessWidget {
  final AssistantSettingsController controller;

  const AssistantHapticsCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsCard(
      child: SwitchListTile(
        key: const Key('assistant-haptics'),
        title: Text(l10n.assistantSettingsHaptics),
        subtitle: Text(l10n.assistantSettingsHapticsDescription),
        secondary: const Icon(Iconsax.mobile),
        value: controller.settings.hapticFeedback,
        onChanged: (value) => controller.change(
          (settings) => settings.copyWith(hapticFeedback: value),
        ),
      ),
    );
  }
}
