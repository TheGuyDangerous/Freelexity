import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/assistant/assistant_settings_screen.dart';
import '../../../utils/constants.dart';
import '../common/settings_link_tile.dart';
import '../common/settings_section.dart';

class AssistantSection extends StatelessWidget {
  const AssistantSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsSection(
      title: l10n.settingsAssistantSection,
      icon: Iconsax.voice_cricle,
      children: [
        SettingsLinkTile(
          title: l10n.settingsAssistantTile(AppConstants.appName),
          description: l10n.settingsAssistantTileDescription,
          icon: Iconsax.magic_star,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const AssistantSettingsScreen(),
            ),
          ),
        ),
      ],
    );
  }
}
