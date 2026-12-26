import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'common/muted_style.dart';

class SettingsHeader extends StatelessWidget {
  const SettingsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.settingsTitle,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.settingsSubtitle,
          style: mutedStyle(theme, theme.textTheme.bodyMedium),
        ),
      ],
    );
  }
}
