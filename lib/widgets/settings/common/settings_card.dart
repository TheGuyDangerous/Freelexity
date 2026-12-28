import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';

class SettingsCard extends StatelessWidget {
  static double get radius => LiquidGlass.isAvailable ? 26 : 16;

  final Widget child;
  final bool isSelected;

  const SettingsCard({super.key, required this.child, this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    final isInsideCard =
        context.findAncestorWidgetOfExactType<SettingsCard>() != null;
    if (LiquidGlass.isAvailable && isInsideCard) return child;
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: isSelected
            ? BorderSide(color: theme.colorScheme.primary, width: 2)
            : BorderSide(
                color: theme.colorScheme.outline.withValues(alpha: 0.1),
              ),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
