import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';

class ModelInUseLabel extends StatelessWidget {
  const ModelInUseLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Iconsax.tick_circle, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 4),
        Text(
          context.l10n.modelsInUse,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
