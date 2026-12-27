import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../models/search_stage.dart';
import '../../../models/thread_part.dart';
import '../../../models/thread_section.dart';

class AnswerStatus extends StatelessWidget {
  final ThreadSection section;

  const AnswerStatus({super.key, required this.section});

  String _stageText(AppLocalizations l10n) => switch (section.stage) {
    SearchStage.searching => l10n.threadStageSearching('Google'),
    SearchStage.reading => l10n.threadStageReading,
    SearchStage.summarizing => l10n.threadStageSummarizing,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final model = section.model;
    final isLoading = section.loading.contains(ThreadPart.answer);
    final isWaiting = isLoading && (section.summary == null || model == null);
    if (!isWaiting && model == null) return const SizedBox.shrink();

    return Semantics(
      liveRegion: isWaiting,
      child: Text(
        isWaiting ? _stageText(l10n) : l10n.threadWrittenBy(model!),
        key: Key(isWaiting ? 'searchStage' : 'answer-model'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
