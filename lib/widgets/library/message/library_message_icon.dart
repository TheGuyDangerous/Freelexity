import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';

class LibraryMessageIcon extends StatelessWidget {
  final IconData icon;

  const LibraryMessageIcon({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (LiquidGlass.isAvailable) {
      return Icon(icon, size: 56, color: theme.hintColor);
    }

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(60),
      ),
      child: Icon(icon, size: 48, color: theme.colorScheme.primary),
    );
  }
}
