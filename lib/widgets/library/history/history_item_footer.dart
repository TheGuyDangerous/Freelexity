import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/format/date_formatter.dart';
import 'history_item_button.dart';

class HistoryItemFooter extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onDelete;

  const HistoryItemFooter({
    super.key,
    required this.item,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final isSaved = item['isSaved'] == true;
    final message = isSaved
        ? l10n.libraryRemovedFromSaved
        : l10n.libraryAddedToSaved;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Text(
            formatTimestamp(item['timestamp'] as String? ?? '', l10n),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const Spacer(),
          HistoryItemButton(
            icon: isSaved ? Iconsax.bookmark_2 : Iconsax.bookmark,
            color: isSaved ? colors.primary : null,
            onPressed: () =>
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(message))),
          ),
          HistoryItemButton(icon: Iconsax.trash, onPressed: onDelete),
        ],
      ),
    );
  }
}
