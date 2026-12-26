import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../models/search_result.dart';
import '../../../services/search/search_answer_builder.dart';

class SearchProgress extends StatelessWidget {
  final SearchStage stage;
  final SearchProviderType? provider;
  final bool isSlow;

  const SearchProgress({
    super.key,
    required this.stage,
    required this.provider,
    required this.isSlow,
  });

  String _stageText(AppLocalizations l10n, SearchProviderType provider) {
    return switch (stage) {
      SearchStage.searching => l10n.threadStageSearching(provider.shortLabel),
      SearchStage.reading => l10n.threadStageReading,
      SearchStage.summarizing => l10n.threadStageSummarizing,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final hintStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final isWaitingForGoogle =
        provider == SearchProviderType.google && stage == SearchStage.searching;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (provider != null)
            Text(
              _stageText(l10n, provider!),
              key: const Key('searchStage'),
              style: theme.textTheme.titleSmall,
            ),
          if (isWaitingForGoogle) ...[
            const SizedBox(height: 4),
            Text(
              l10n.threadGoogleSlowHint,
              key: const Key('googleSlowSearchHint'),
              style: hintStyle,
            ),
          ],
          if (isSlow) ...[
            const SizedBox(height: 4),
            Text(
              l10n.threadTakingLong,
              key: const Key('slowSearchHint'),
              style: hintStyle,
            ),
          ],
        ],
      ),
    );
  }
}
