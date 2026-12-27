import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/assistant/assistant_settings_controller.dart';
import '../common/glass_switch_tile.dart';
import '../common/settings_card.dart';

class AssistantHapticsCard extends StatelessWidget {
  final AssistantSettingsController controller;

  const AssistantHapticsCard({super.key, required this.controller});

  void _change(bool value) =>
      controller.change((settings) => settings.copyWith(hapticFeedback: value));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsCard(
      child: GlassSwitchTile(
        title: l10n.assistantSettingsHaptics,
        description: l10n.assistantSettingsHapticsDescription,
        icon: Iconsax.mobile,
        value: controller.settings.hapticFeedback,
        onChanged: _change,
        fallback: SwitchListTile(
          key: const Key('assistant-haptics'),
          title: Text(l10n.assistantSettingsHaptics),
          subtitle: Text(l10n.assistantSettingsHapticsDescription),
          secondary: const Icon(Iconsax.mobile),
          value: controller.settings.hapticFeedback,
          onChanged: _change,
        ),
      ),
    );
  }
}
