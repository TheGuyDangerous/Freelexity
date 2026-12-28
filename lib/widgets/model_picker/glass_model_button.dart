import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoButton, CupertinoTheme;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

class GlassModelButton extends StatelessWidget {
  final String? modelName;
  final VoidCallback onPressed;

  const GlassModelButton({
    super.key,
    required this.modelName,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = modelName;
    final color = name == null
        ? CupertinoTheme.of(context).primaryColor
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Flexible(
            child: Text(
              name ?? l10n.modelChoose,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              semanticsLabel: name == null ? null : l10n.modelButtonLabel(name),
              style: TextStyle(color: color, fontSize: 15, letterSpacing: -0.2),
            ),
          ),
          Icon(Iconsax.arrow_down_1, size: 16, color: color),
        ],
      ),
    );
  }
}
