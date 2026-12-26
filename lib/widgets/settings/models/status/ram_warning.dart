import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../screens/settings/models/ram_fit.dart';
import '../../../../utils/format/byte_format.dart';

class RamWarning extends StatelessWidget {
  final int ramBytes;
  final ModelManagerController controller;

  const RamWarning({
    super.key,
    required this.ramBytes,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final memory = controller.memoryInfo;
    final fit = controller.ramFit(ramBytes);
    if (memory == null || fit == RamFit.fits) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isTooLarge = fit == RamFit.tooLarge;
    final color = isTooLarge ? theme.colorScheme.error : Colors.orange;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(Iconsax.danger, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              isTooLarge
                  ? l10n.modelsTooLarge(formatBytes(memory.totalBytes, l10n))
                  : l10n.modelsRamTight(
                      formatBytes(memory.availableBytes, l10n),
                    ),
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
