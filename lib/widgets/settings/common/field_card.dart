import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'settings_card.dart';

class FieldCard extends StatelessWidget {
  final Widget child;

  const FieldCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (LiquidGlass.isAvailable) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SettingsCard(child: child),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
