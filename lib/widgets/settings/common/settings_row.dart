import 'package:material_ui/material_ui.dart';

import 'muted_style.dart';
import 'settings_icon.dart';

class SettingsRow extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Widget trailing;
  final VoidCallback? onTap;

  const SettingsRow({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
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
      trailing: trailing,
      onTap: onTap,
    );
  }
}
