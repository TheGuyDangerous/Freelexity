import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/settings_controller.dart';
import '../ambiguity/ambiguity_threshold_panel.dart';
import '../settings_section.dart';
import '../settings_switch_tile.dart';

class DisambiguationSection extends StatelessWidget {
  final SettingsController controller;

  const DisambiguationSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsSection(
      title: l10n.settingsDisambiguationSection,
      icon: Iconsax.message_question,
      children: [
        SettingsSwitchTile(
          title: l10n.settingsAmbiguityDetection,
          description: l10n.settingsAmbiguityDetectionDescription,
          icon: Iconsax.information,
          value: controller.detectAmbiguity,
          onChanged: (value) =>
              controller.change(() => controller.detectAmbiguity = value),
        ),
        if (controller.detectAmbiguity) ...[
          const SizedBox(height: 16),
          AmbiguityThresholdPanel(
            threshold: controller.ambiguityThreshold,
            onChanged: (value) =>
                controller.change(() => controller.ambiguityThreshold = value),
          ),
        ],
      ],
    );
  }
}
