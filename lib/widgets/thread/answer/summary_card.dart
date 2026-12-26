import 'package:material_ui/material_ui.dart';

import '../../../models/thread_section.dart';
import 'answer_body.dart';
import 'answer_header.dart';

class SummaryCard extends StatelessWidget {
  final ThreadSection section;
  final VoidCallback? onRetry;
  final VoidCallback? onContinue;
  final ValueChanged<String> onSpeakPressed;
  final bool isSpeaking;

  const SummaryCard({
    super.key,
    required this.section,
    required this.onRetry,
    required this.onContinue,
    required this.onSpeakPressed,
    required this.isSpeaking,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnswerHeader(
              section: section,
              isSpeaking: isSpeaking,
              onSpeakPressed: onSpeakPressed,
            ),
            const SizedBox(height: 8),
            AnswerBody(
              section: section,
              onRetry: onRetry,
              onContinue: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}
