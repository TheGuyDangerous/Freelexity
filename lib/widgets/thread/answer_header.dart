import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

class AnswerHeader extends StatelessWidget {
  final String? model;
  final bool isSpeaking;
  final VoidCallback? onSpeakPressed;

  const AnswerHeader({
    super.key,
    required this.model,
    required this.isSpeaking,
    required this.onSpeakPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Row(
      children: [
        Icon(Iconsax.magic_star, color: theme.colorScheme.primary, size: 24),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.threadAnswer,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (model != null)
                Text(
                  l10n.threadWrittenBy(model!),
                  key: const Key('answer-model'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(
            isSpeaking ? Iconsax.volume_slash : Iconsax.volume_high,
            size: 20,
          ),
          onPressed: onSpeakPressed,
        ),
      ],
    );
  }
}
