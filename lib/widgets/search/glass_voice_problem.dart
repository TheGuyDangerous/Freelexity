import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoButton;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

class GlassVoiceProblem extends StatelessWidget {
  final String text;
  final VoidCallback? onOpenSettings;
  final VoidCallback onDismissed;

  const GlassVoiceProblem({
    super.key,
    required this.text,
    required this.onOpenSettings,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    const textStyle = TextStyle(fontSize: 15, letterSpacing: -0.2);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.only(start: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(text, style: textStyle),
                ),
              ),
              CupertinoButton(
                onPressed: onDismissed,
                child: Icon(
                  Iconsax.close_circle,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                  semanticLabel: l10n.messageDismiss,
                ),
              ),
            ],
          ),
          if (onOpenSettings != null)
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: onOpenSettings,
              child: Text(l10n.voiceProblemOpenSettings, style: textStyle),
            ),
        ],
      ),
    );
  }
}
