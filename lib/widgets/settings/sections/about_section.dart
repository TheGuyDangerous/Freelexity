import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/license/license_screen.dart';
import '../../../utils/constants.dart';
import '../common/settings_link_tile.dart';
import '../common/settings_section.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsSection(
      title: l10n.settingsAboutSection,
      icon: Iconsax.info_circle,
      children: [
        SettingsLinkTile(
          title: l10n.settingsAboutApp(AppConstants.appName),
          description: l10n.settingsAboutAppDescription,
          icon: Iconsax.info_circle,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const LicenseScreen()),
          ),
        ),
      ],
    );
  }
}
