import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/settings_controller.dart';
import '../search/search_provider_settings.dart';
import '../common/settings_info_dialog.dart';
import '../common/settings_section.dart';
import '../common/settings_switch_tile.dart';

class SearchSection extends StatelessWidget {
  final SettingsController controller;

  const SearchSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsSection(
      title: l10n.settingsSearchSection,
      icon: Iconsax.search_normal,
      children: [
        SearchProviderSettings(
          provider: controller.searchProvider,
          hasBraveApiKey: controller.braveApiKey.text.trim().isNotEmpty,
          onChanged: (provider) =>
              controller.change(() => controller.searchProvider = provider),
        ),
        const SizedBox(height: 16),
        SettingsSwitchTile(
          title: l10n.settingsImageSearch,
          description: l10n.settingsImageSearchDescription,
          icon: Iconsax.image,
          value: controller.enableImageSearch,
          onChanged: (value) =>
              controller.change(() => controller.enableImageSearch = value),
          onInfoPressed: () => SettingsInfoDialog.show(
            context,
            title: l10n.settingsImageSearchDialogTitle,
            text: l10n.settingsImageSearchDialogBody,
          ),
        ),
      ],
    );
  }
}
