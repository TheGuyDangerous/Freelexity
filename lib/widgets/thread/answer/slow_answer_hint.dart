import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class SlowAnswerHint extends StatelessWidget {
  const SlowAnswerHint({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        context.l10n.threadTakingLong,
        key: const Key('slowSearchHint'),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
