import 'package:material_ui/material_ui.dart';

import 'answer_header.dart';

class SummaryCard extends StatelessWidget {
  final String summary;
  final String? model;
  final ValueChanged<String>? onSpeakPressed;
  final bool isSpeaking;

  const SummaryCard({
    super.key,
    required this.summary,
    this.model,
    required this.onSpeakPressed,
    required this.isSpeaking,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSpeakPressed = this.onSpeakPressed;

    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnswerHeader(
              model: model,
              isSpeaking: isSpeaking,
              onSpeakPressed: onSpeakPressed == null
                  ? null
                  : () => onSpeakPressed(summary),
            ),
            const SizedBox(height: 8),
            if (summary.isEmpty)
              const LinearProgressIndicator()
            else
              Text(summary, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
