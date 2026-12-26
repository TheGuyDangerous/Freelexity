import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/summarization/summarization_settings_screen.dart';
import '../../../services/llm/llm_changes.dart';
import '../../../services/llm/llm_settings.dart';
import '../common/settings_link_tile.dart';
import 'summarization_provider_labels.dart';

class SummarizationSettingsTile extends StatefulWidget {
  final VoidCallback? onChanged;

  const SummarizationSettingsTile({super.key, this.onChanged});

  @override
  State<SummarizationSettingsTile> createState() =>
      _SummarizationSettingsTileState();
}

class _SummarizationSettingsTileState extends State<SummarizationSettingsTile> {
  SummarizationProviderType? _provider;

  @override
  void initState() {
    super.initState();
    llmChanges.addListener(_loadProvider);
    _loadProvider();
  }

  @override
  void dispose() {
    llmChanges.removeListener(_loadProvider);
    super.dispose();
  }

  Future<void> _loadProvider() async {
    final settings = await LlmSettingsStore().load();
    if (mounted) setState(() => _provider = settings.provider);
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SummarizationSettingsScreen(),
      ),
    );
    await _loadProvider();
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = _provider;

    return SettingsLinkTile(
      key: const Key('summarization-settings'),
      title: l10n.summarizationSettingTitle,
      description: provider == null
          ? l10n.loading
          : l10n.summarizationSettingUsing(provider.label(l10n)),
      icon: Iconsax.cpu,
      onTap: _openSettings,
    );
  }
}
