import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import 'history_card.dart';

class HistoryItem extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const HistoryItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dismissible(
      key: ValueKey(item['timestamp']),
      background: Container(
        color: theme.colorScheme.errorContainer,
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 20),
        child: Icon(Iconsax.trash, color: theme.colorScheme.onErrorContainer),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: onTap,
        child: HistoryCard(item: item, onDelete: onDelete),
      ),
    );
  }
}
