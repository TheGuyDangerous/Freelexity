import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/assistant/assistant_settings_controller.dart';
import '../common/glass_switch_tile.dart';
import '../common/settings_card.dart';

class AssistantListenCard extends StatelessWidget {
  final AssistantSettingsController controller;

  const AssistantListenCard({super.key, required this.controller});

  void _change(bool value) =>
      controller.change((settings) => settings.copyWith(listenOnOpen: value));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsCard(
      child: GlassSwitchTile(
        title: l10n.assistantSettingsListenOnOpen,
        description: l10n.assistantSettingsListenOnOpenDescription,
        icon: Iconsax.microphone,
        value: controller.settings.listenOnOpen,
        onChanged: _change,
        fallback: SwitchListTile(
          key: const Key('assistant-listen-on-open'),
          title: Text(l10n.assistantSettingsListenOnOpen),
          subtitle: Text(l10n.assistantSettingsListenOnOpenDescription),
          secondary: const Icon(Iconsax.microphone),
          value: controller.settings.listenOnOpen,
          onChanged: _change,
        ),
      ),
    );
  }
}
