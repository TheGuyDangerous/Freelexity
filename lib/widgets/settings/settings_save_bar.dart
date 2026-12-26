import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'settings_save_button.dart';

class SettingsSaveBar extends StatelessWidget {
  final bool isValidating;
  final VoidCallback onSave;

  const SettingsSaveBar({
    super.key,
    required this.isValidating,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.settingsUnsavedChanges,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          SettingsSaveButton(isValidating: isValidating, onPressed: onSave),
        ],
      ),
    );
  }
}
