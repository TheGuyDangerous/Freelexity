import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../screens/settings/models/model_manager_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/settings/summarization/summarization_settings_screen.dart';
import '../../services/llm/llm_changes.dart';
import '../../services/llm/llm_settings.dart';
import '../settings/common/muted_style.dart';
import '../settings/summarization/summarization_provider_labels.dart';

class ModelSetupTile extends StatelessWidget {
  final SummarizationProviderType provider;

  const ModelSetupTile({super.key, required this.provider});

  bool get _needsKey =>
      provider == SummarizationProviderType.claude ||
      provider == SummarizationProviderType.groq;

  Widget get _screen => switch (provider) {
    SummarizationProviderType.localServer =>
      const SummarizationSettingsScreen(),
    SummarizationProviderType.onDevice => const ModelManagerScreen(),
    _ => const SettingsScreen(),
  };

  Future<void> _open(BuildContext context) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => _screen));
    llmChanges.value++;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            provider.description(l10n),
            style: mutedStyle(theme, theme.textTheme.bodySmall),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: Key('set-up-${provider.storageValue}'),
              onPressed: () => _open(context),
              child: Text(_needsKey ? l10n.modelAddKey : l10n.modelSetUp),
            ),
          ),
        ],
      ),
    );
  }
}
