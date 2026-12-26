import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../utils/constants.dart';

class DefaultAssistantStatus extends StatelessWidget {
  final bool isDefault;

  const DefaultAssistantStatus({super.key, required this.isDefault});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        key: const Key('assistant-default-status'),
        children: [
          Icon(
            isDefault ? Iconsax.tick_circle : Iconsax.info_circle,
            color: isDefault
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isDefault
                  ? l10n.assistantSettingsIsDefault(AppConstants.appName)
                  : l10n.assistantSettingsNotDefault(AppConstants.appName),
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
