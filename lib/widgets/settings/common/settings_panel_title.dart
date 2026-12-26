import 'package:material_ui/material_ui.dart';

import 'settings_icon.dart';

class SettingsPanelTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const SettingsPanelTitle({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        SettingsIcon(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
