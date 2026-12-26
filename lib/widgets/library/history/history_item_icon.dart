import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

class HistoryItemIcon extends StatelessWidget {
  final bool isSaved;

  const HistoryItemIcon({super.key, required this.isSaved});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        isSaved ? Iconsax.bookmark : Iconsax.clock,
        color: theme.colorScheme.onPrimaryContainer,
        size: 22,
      ),
    );
  }
}
