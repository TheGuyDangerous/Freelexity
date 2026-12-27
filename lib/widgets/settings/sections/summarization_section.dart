import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/settings_controller.dart';
import '../common/settings_group.dart';
import '../common/settings_section.dart';
import '../common/settings_switch_tile.dart';
import '../summarization/summarization_settings_tile.dart';

class SummarizationSection extends StatelessWidget {
  final SettingsController controller;

  const SummarizationSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsSection(
      title: l10n.settingsSummarizationSection,
      icon: Iconsax.cpu,
      children: [
        SettingsGroup(
          children: [
            const SummarizationSettingsTile(),
            SettingsSwitchTile(
              title: l10n.settingsWriteLive,
              description: l10n.settingsWriteLiveDescription,
              icon: Iconsax.magicpen,
              value: controller.writeAnswerLive,
              onChanged: (value) =>
                  controller.change(() => controller.writeAnswerLive = value),
            ),
          ],
        ),
      ],
    );
  }
}
