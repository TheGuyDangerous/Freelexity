import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/settings_controller.dart';
import '../common/settings_section.dart';
import '../common/settings_switch_tile.dart';

class PrivacySection extends StatelessWidget {
  final SettingsController controller;

  const PrivacySection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsSection(
      title: l10n.settingsPrivacySection,
      icon: Iconsax.shield,
      children: [
        SettingsSwitchTile(
          title: l10n.settingsIncognito,
          description: l10n.settingsIncognitoDescription,
          icon: Iconsax.user_minus,
          value: controller.isIncognitoMode,
          onChanged: (value) =>
              controller.change(() => controller.isIncognitoMode = value),
        ),
      ],
    );
  }
}
