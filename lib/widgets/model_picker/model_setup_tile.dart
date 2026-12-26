import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../services/llm/llm_settings.dart';
import '../settings/common/muted_style.dart';
import '../settings/summarization/summarization_provider_labels.dart';
import 'open_model_setup.dart';

class ModelSetupTile extends StatelessWidget {
  final SummarizationProviderType provider;

  const ModelSetupTile({super.key, required this.provider});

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
              onPressed: () => openModelSetup(context, provider),
              child: Text(
                provider == SummarizationProviderType.claude
                    ? l10n.modelAddKey
                    : l10n.modelSetUp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
