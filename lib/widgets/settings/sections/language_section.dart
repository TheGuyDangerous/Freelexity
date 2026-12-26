import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../language/language_settings_tile.dart';
import '../common/settings_section.dart';

class LanguageSection extends StatelessWidget {
  const LanguageSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: context.l10n.settingsLanguageSection,
      icon: Iconsax.language_square,
      children: const [LanguageSettingsTile()],
    );
  }
}
