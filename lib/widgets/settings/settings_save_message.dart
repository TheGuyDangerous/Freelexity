import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'settings_save_button.dart';

class SettingsSaveMessage extends StatelessWidget {
  final VoidCallback onSave;

  const SettingsSaveMessage({super.key, required this.onSave});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.settingsUnsavedChanges,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        SettingsSaveButton(onPressed: onSave),
      ],
    );
  }
}
