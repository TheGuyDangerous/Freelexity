import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../utils/constants.dart';
import '../../../common/glass/glass_button.dart';
import '../../../common/glass/glass_symbols.dart';
import '../../common/settings_card.dart';
import 'assistant_setup_hints.dart';
import 'default_assistant_status.dart';

class AssistantSetupCard extends StatelessWidget {
  final bool? isDefaultAssistant;
  final VoidCallback onOpenPhoneSettings;

  const AssistantSetupCard({
    super.key,
    required this.isDefaultAssistant,
    required this.onOpenPhoneSettings,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final isDefault = isDefaultAssistant ?? false;
    final text = isDefault
        ? l10n.assistantSettingsChangeDefault
        : l10n.assistantSettingsSetDefault;

    return SettingsCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.assistantSettingsIntro(AppConstants.appName),
              style: textTheme.bodyMedium,
            ),
            if (isDefaultAssistant != null)
              DefaultAssistantStatus(isDefault: isDefault),
            const SizedBox(height: 12),
            GlassButton(
              text: text,
              symbol: GlassSymbols.phoneSettings,
              onPressed: onOpenPhoneSettings,
              fallback: FilledButton.tonalIcon(
                key: const Key('assistant-open-system-settings'),
                onPressed: onOpenPhoneSettings,
                icon: const Icon(Iconsax.setting_2),
                label: Text(text),
              ),
            ),
            AssistantSetupHints(isDefault: isDefault),
          ],
        ),
      ),
    );
  }
}
