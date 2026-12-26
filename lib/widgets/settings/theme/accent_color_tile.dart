import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../common/settings_link_tile.dart';
import 'accent_color_dialog.dart';
import 'accent_color_dot.dart';

class AccentColorTile extends StatelessWidget {
  final Color color;

  const AccentColorTile({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return SettingsLinkTile(
      title: context.l10n.settingsAccentColor,
      description: context.l10n.settingsAccentColorDescription,
      icon: Iconsax.colorfilter,
      trailing: AccentColorDot(color: color),
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => const AccentColorDialog(),
      ),
    );
  }
}
