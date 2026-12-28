import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import '../../settings/common/settings_icon.dart';

class HistoryItemIcon extends StatelessWidget {
  final bool isSaved;

  const HistoryItemIcon({super.key, required this.isSaved});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final icon = isSaved ? Iconsax.bookmark : Iconsax.clock;
    if (LiquidGlass.isAvailable) return SettingsIcon(icon);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: theme.colorScheme.onPrimaryContainer, size: 22),
    );
  }
}
