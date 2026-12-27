import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../theme/theme_provider.dart';
import '../common/settings_group.dart';
import '../common/settings_section.dart';
import '../common/settings_switch_tile.dart';
import '../theme/accent_color_tile.dart';

class ThemeSection extends StatelessWidget {
  const ThemeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return SettingsSection(
      title: l10n.settingsThemeSection,
      icon: Iconsax.brush_2,
      children: [
        SettingsGroup(
          children: [
            SettingsSwitchTile(
              title: l10n.settingsDarkMode,
              description: l10n.settingsDarkModeDescription,
              icon: Iconsax.moon,
              value: themeProvider.isDarkMode,
              onChanged: (_) => themeProvider.toggleTheme(),
            ),
            AccentColorTile(color: themeProvider.seedColor),
          ],
        ),
      ],
    );
  }
}
