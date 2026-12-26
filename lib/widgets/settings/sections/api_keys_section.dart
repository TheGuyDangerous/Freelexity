import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/settings_controller.dart';
import '../claude/claude_key_card.dart';
import '../common/settings_section.dart';
import '../search/api_key_input.dart';

class ApiKeysSection extends StatelessWidget {
  final SettingsController controller;

  const ApiKeysSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsSection(
      title: l10n.settingsApiKeysSection,
      icon: Iconsax.key,
      children: [
        const ClaudeKeyCard(),
        if (!controller.useGoogleSearch)
          ApiKeyInput(
            label: l10n.settingsBraveApiKey,
            controller: controller.braveApiKey,
            icon: Iconsax.search_normal,
            onChanged: controller.markChanged,
          ),
        ApiKeyInput(
          key: const Key('groq-key'),
          label: l10n.settingsGroqApiKey,
          controller: controller.groqApiKey,
          icon: Iconsax.code,
          onChanged: controller.markChanged,
        ),
      ],
    );
  }
}
