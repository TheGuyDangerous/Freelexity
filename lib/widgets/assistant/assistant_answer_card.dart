import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/voice_assistant_models.dart';
import '../../utils/spoken_text.dart';

/// The compact answer shown above the voice circle: the question, a few
/// lines of the summary, up to three source chips and "Open in app".
class AssistantAnswerCard extends StatelessWidget {
  const AssistantAnswerCard({
    super.key,
    required this.answer,
    required this.onOpenInApp,
    this.onOpenSource,
    this.maxSources = 3,
  });

  final VoiceAnswer answer;
  final VoidCallback onOpenInApp;
  final ValueChanged<AnswerSource>? onOpenSource;
  final int maxSources;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sources = answer.sources.take(maxSources).toList();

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
            if (sources.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (var i = 0; i < sources.length; i++)
                    ActionChip(
                      key: ValueKey('assistant-source-$i'),
                      avatar: const Icon(Icons.public, size: 16),
                      label: Text(
                        sources[i].host.isNotEmpty
                            ? sources[i].host
                            : sources[i].title,
                        overflow: TextOverflow.ellipsis,
                      ),
                      tooltip: sources[i].title,
                      visualDensity: VisualDensity.compact,
                      onPressed: onOpenSource == null
                          ? null
                          : () => onOpenSource!(sources[i]),
                    ),
                ],
              ),
            ],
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
