import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../common/muted_style.dart';

class SavedClaudeKey extends StatelessWidget {
  const SavedClaudeKey({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(Iconsax.shield_tick, color: theme.colorScheme.primary),
        title: Text(context.l10n.claudeKeyLabel),
        subtitle: Text(
          context.l10n.claudeKeySaved,
          style: mutedStyle(theme, theme.textTheme.bodySmall),
        ),
      ),
    );
  }
}
