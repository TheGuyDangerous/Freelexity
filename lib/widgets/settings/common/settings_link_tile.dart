import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'settings_card.dart';
import 'settings_row.dart';

class SettingsLinkTile extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;

  const SettingsLinkTile({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SettingsCard(
      child: SettingsRow(
        title: title,
        description: description,
        icon: icon,
        trailing:
            trailing ??
            Icon(
              Iconsax.arrow_right_3,
              size: LiquidGlass.isAvailable ? 16 : null,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
        onTap: onTap,
      ),
    );
  }
}
