import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../utils/format/number_formatter.dart';
import '../../common/muted_style.dart';
import '../../../../services/llm/on_device/storage/stored_model.dart';

class ModelSpeedLabel extends StatelessWidget {
  final StoredModel model;
  final double speed;

  const ModelSpeedLabel({super.key, required this.model, required this.speed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        key: Key('speed-${model.fileName}'),
        children: [
          Icon(
            Iconsax.flash_1,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              l10n.modelsSpeed(formatNumber(speed, l10n, decimalDigits: 1)),
              style: mutedStyle(theme, theme.textTheme.bodySmall),
            ),
          ),
        ],
      ),
    );
  }
}
