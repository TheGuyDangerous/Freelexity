import 'package:material_ui/material_ui.dart';

import 'web_check.dart';
import 'web_check_texts.dart';

class WebCheckHeader extends StatelessWidget {
  final WebCheck check;
  final WebCheckTexts texts;

  const WebCheckHeader({super.key, required this.check, required this.texts});

  String get _message {
    if (check.isSolved) return texts.solvedMessage;
    return check.isRepeated ? texts.again : texts.message;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Semantics(
            header: true,
            child: Text(
              check.isSolved ? texts.solvedTitle : texts.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Text(
              _message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
