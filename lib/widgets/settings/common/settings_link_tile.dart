import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import 'muted_style.dart';
import 'settings_card.dart';
import 'settings_icon.dart';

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
      child: ListTile(
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          description,
          style: mutedStyle(theme, theme.textTheme.bodyMedium),
        ),
        leading: SettingsIcon(icon),
        trailing:
            trailing ??
            Icon(
              Iconsax.arrow_right_3,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
        onTap: onTap,
      ),
    );
  }
}
