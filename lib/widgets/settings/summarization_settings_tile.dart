import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';

import '../../l10n/l10n.dart';
import '../../screens/settings/summarization_settings_screen.dart';
import '../../services/llm/llm_settings.dart';

/// The settings-screen entry for summarization: shows the provider in use
/// and opens [SummarizationSettingsScreen].
class SummarizationSettingsTile extends StatefulWidget {
  const SummarizationSettingsTile({super.key, this.onChanged});

  /// Called after the summarization screen closes, so the settings screen
  /// can re-check which API keys it needs.
  final VoidCallback? onChanged;

  @override
  State<SummarizationSettingsTile> createState() =>
      _SummarizationSettingsTileState();
}

class _SummarizationSettingsTileState extends State<SummarizationSettingsTile> {
  SummarizationProviderType? _provider;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final settings = await LlmSettingsStore().load();
    if (mounted) setState(() => _provider = settings.provider);
  }

  Future<void> _open() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SummarizationSettingsScreen(),
      ),
    );
    await _load();
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final provider = _provider;
    final l10n = context.l10n;
    // A Material, not a decorated Container, so the ListTile's ink shows.
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: const Key('summarization-settings'),
        title: Text(
          l10n.summarizationSettingTitle,
          style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface),
        ),
        subtitle: Text(
          provider == null
              ? l10n.loading
              : l10n.summarizationSettingUsing(provider.label(l10n)),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Iconsax.cpu, color: scheme.primary, size: 20),
        ),
        trailing: Icon(
          Iconsax.arrow_right_3,
          color: scheme.onSurface.withValues(alpha: 0.5),
        ),
        onTap: _open,
      ),
    );
  }
}
