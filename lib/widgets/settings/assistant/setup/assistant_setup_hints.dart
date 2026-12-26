import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../utils/constants.dart';

class AssistantSetupHints extends StatelessWidget {
  final bool isDefault;

  const AssistantSetupHints({super.key, required this.isDefault});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isDefault) ...[
          const SizedBox(height: 8),
          Text(
            l10n.assistantSettingsSetDefaultHint(AppConstants.appName),
            style: theme.textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 12),
        Text(
          l10n.assistantSettingsLanguageNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
