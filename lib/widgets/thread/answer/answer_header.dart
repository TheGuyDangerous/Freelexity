import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../models/thread_section.dart';
import 'answer_status.dart';
import 'read_aloud_button.dart';

class AnswerHeader extends StatelessWidget {
  final ThreadSection section;
  final bool isSpeaking;
  final ValueChanged<String> onSpeakPressed;

  const AnswerHeader({
    super.key,
    required this.section,
    required this.isSpeaking,
    required this.onSpeakPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(Iconsax.magic_star, color: theme.colorScheme.primary, size: 24),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.threadAnswer,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              AnswerStatus(section: section),
            ],
          ),
        ),
        ReadAloudButton(
          isSpeaking: isSpeaking,
          onPressed: section.isAnswered
              ? () => onSpeakPressed(section.summary!)
              : null,
        ),
      ],
    );
  }
}
