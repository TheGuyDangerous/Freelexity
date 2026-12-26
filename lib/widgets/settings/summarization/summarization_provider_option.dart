import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../services/llm/llm_settings.dart';
import '../common/muted_style.dart';
import '../common/settings_card.dart';
import '../common/settings_icon.dart';
import 'summarization_provider_labels.dart';

class SummarizationProviderOption extends StatelessWidget {
  final SummarizationProviderType type;
  final bool isSelected;
  final VoidCallback onTap;

  const SummarizationProviderOption({
    super.key,
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;

    return SettingsCard(
      isSelected: isSelected,
      child: ListTile(
        key: Key('provider-${type.storageValue}'),
        selected: isSelected,
        onTap: onTap,
        leading: SettingsIcon(type.icon),
        title: Text(
          type.label(l10n),
          style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface),
        ),
        subtitle: Text(
          type.description(l10n),
          style: mutedStyle(theme, theme.textTheme.bodyMedium),
        ),
        trailing: Icon(
          isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isSelected ? scheme.primary : scheme.outline,
        ),
      ),
    );
  }
}
