import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import 'glass_switch_tile.dart';
import 'muted_style.dart';
import 'settings_card.dart';
import 'settings_icon.dart';

class SettingsSwitchTile extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onInfoPressed;

  const SettingsSwitchTile({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.value,
    required this.onChanged,
    this.onInfoPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SettingsCard(
      child: GlassSwitchTile(
        title: title,
        description: description,
        icon: icon,
        value: value,
        onChanged: onChanged,
        onInfoPressed: onInfoPressed,
        fallback: SwitchListTile(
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
          value: value,
          onChanged: onChanged,
          secondary: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SettingsIcon(icon),
              if (onInfoPressed != null)
                IconButton(
                  icon: Icon(
                    Iconsax.info_circle,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                  onPressed: onInfoPressed,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
