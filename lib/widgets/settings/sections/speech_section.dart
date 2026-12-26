import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/settings_controller.dart';
import '../common/settings_info_dialog.dart';
import '../common/settings_section.dart';
import '../common/settings_switch_tile.dart';

class SpeechSection extends StatelessWidget {
  final SettingsController controller;

  const SpeechSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsSection(
      title: l10n.settingsSpeechSection,
      icon: Iconsax.microphone,
      children: [
        SettingsSwitchTile(
          title: l10n.settingsWhisper,
          description: l10n.settingsWhisperDescription,
          icon: Iconsax.voice_square,
          value: controller.useWhisperModel,
          onChanged: (value) =>
              controller.change(() => controller.useWhisperModel = value),
          onInfoPressed: () => SettingsInfoDialog.show(
            context,
            title: l10n.settingsWhisperDialogTitle,
            text: l10n.settingsWhisperDialogBody,
          ),
        ),
      ],
    );
  }
}
