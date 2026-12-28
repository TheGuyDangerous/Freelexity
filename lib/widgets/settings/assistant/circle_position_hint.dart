import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../common/glass/glass_button.dart';

class CirclePositionHint extends StatelessWidget {
  final bool isMoved;
  final VoidCallback onReset;

  const CirclePositionHint({
    super.key,
    required this.isMoved,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.assistantSettingsPositionHint,
              style: theme.textTheme.bodySmall,
            ),
          ),
          if (isMoved)
            GlassButton(
              text: l10n.assistantSettingsPositionReset,
              onPressed: onReset,
              fallback: TextButton(
                key: const Key('assistant-position-reset'),
                onPressed: onReset,
                child: Text(l10n.assistantSettingsPositionReset),
              ),
            ),
        ],
      ),
    );
  }
}
