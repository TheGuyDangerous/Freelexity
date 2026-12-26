import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/answer_source.dart';
import '../../models/voice_answer.dart';
import '../../utils/spoken_text.dart';
import 'assistant_source_chips.dart';

class AssistantAnswerCard extends StatelessWidget {
  final VoiceAnswer answer;
  final VoidCallback onOpenInApp;
  final ValueChanged<AnswerSource>? onOpenSource;
  final int maxSources;

  const AssistantAnswerCard({
    super.key,
    required this.answer,
    required this.onOpenInApp,
    this.onOpenSource,
    this.maxSources = 3,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      elevation: 6,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              answer.query,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              toSpokenText(answer.summary, maxChars: 2000),
              key: const ValueKey('assistant-answer-summary'),
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
            AssistantSourceChips(
              sources: answer.sources.take(maxSources).toList(),
              onOpenSource: onOpenSource,
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: const ValueKey('assistant-open-in-app'),
                onPressed: onOpenInApp,
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(context.l10n.assistantOpenInApp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
