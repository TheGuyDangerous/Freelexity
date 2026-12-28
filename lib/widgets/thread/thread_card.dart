import 'package:material_ui/material_ui.dart';

import '../../utils/liquid_glass.dart';

BoxDecoration threadCard(BuildContext context, Color color) {
  final isGlass = LiquidGlass.isAvailable;

  return BoxDecoration(
    color: isGlass ? Theme.of(context).colorScheme.surface : color,
    borderRadius: BorderRadius.circular(isGlass ? 26 : 12),
  );
}
