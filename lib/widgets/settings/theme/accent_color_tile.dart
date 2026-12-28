import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../theme/theme_provider.dart';
import '../../common/glass/glass_color_row.dart';
import '../common/settings_link_tile.dart';
import 'accent_color_dialog.dart';
import 'accent_color_dot.dart';

class AccentColorTile extends StatelessWidget {
  final Color color;

  const AccentColorTile({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return GlassColorRow(
      label: l10n.settingsAccentColor,
      colors: AccentColorDialog.colors.toSet().toList(),
      selected: color,
      onSelected: (picked) => ThemeProvider.of(context).updateSeedColor(picked),
      child: SettingsLinkTile(
        title: l10n.settingsAccentColor,
        description: l10n.settingsAccentColorDescription,
        icon: Iconsax.colorfilter,
        trailing: AccentColorDot(color: color),
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => const AccentColorDialog(),
        ),
      ),
    );
  }
}
