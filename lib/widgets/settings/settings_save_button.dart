import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

class SettingsSaveButton extends StatelessWidget {
  final VoidCallback onPressed;

  const SettingsSaveButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Text(context.l10n.settingsSave),
    );
  }
}
